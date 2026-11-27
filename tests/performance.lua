local ns, wheel, cursor, ui = ...

local sectorCalls, learnCalls = 0, 0
local sector, learn = ns.Geometry.Sector, ns.LearnSlots
ns.Geometry.Sector = function(...) sectorCalls = sectorCalls + 1; return sector(...) end
ns.LearnSlots = function(...) learnCalls = learnCalls + 1; return learn(...) end
C_ChatInfo = { PerformEmote = function() return false end }
function UnitExists() return false end

local function Calls(method) return ui.calls[method] or 0 end

-- A resting cursor costs one API call per frame and no geometry or repainting.
SlashCmdList.WHEELY('reset')
cursor(500, 400); Wheely:OnBinding('down')
local textures, sectors = Calls('SetTexture'), sectorCalls
for _ = 1, 100 do wheel.scripts.OnUpdate(wheel) end
assert(sectorCalls == sectors, 'An unmoved cursor must not recompute the sector')

-- Moving the selection only swaps highlights; icons are painted once per page.
for _, position in ipairs({ { 500, 516 }, { 616, 400 }, { 500, 284 }, { 384, 400 } }) do
    cursor(position[1], position[2]); wheel.scripts.OnUpdate(wheel)
end
assert(Calls('SetTexture') == textures, 'Selection changes must not reload icon textures')
wheel:ChangePage(-1)
assert(Calls('SetTexture') == textures + ns.SlotsPerPage, 'A page change repaints each icon once')
wheel:Hide(); Wheely:OnBinding('up')

-- A stale selection highlight must not survive into the next opening.
cursor(500, 400); Wheely:OnBinding('down'); cursor(500, 516); wheel.scripts.OnUpdate(wheel)
wheel:Hide()
cursor(500, 400); Wheely:OnBinding('down')
assert(wheel.selected == nil)
wheel:Hide()

-- Ranking runs only after something changed it.
learnCalls = 0
for _ = 1, 3 do cursor(500, 400); Wheely:OnBinding('down'); wheel:Hide() end
assert(learnCalls == 0, 'Unchanged usage must not re-rank on every opening')
cursor(500, 400); Wheely:OnBinding('down'); cursor(500, 516); Wheely:OnBinding('up')
cursor(500, 400); Wheely:OnBinding('down'); wheel:Hide()
cursor(500, 400); Wheely:OnBinding('down'); wheel:Hide()
assert(learnCalls == 1, 'A confirmed emote re-ranks exactly once')
SlashCmdList.WHEELY('set 1 KISS')
cursor(500, 400); Wheely:OnBinding('down'); wheel:Hide()
assert(learnCalls == 2, 'A manual assignment re-ranks on the next opening')

ns.Geometry.Sector, ns.LearnSlots = sector, learn
print('PASS: idle cursor, highlight-only selection, per-page painting, cached ranking')
