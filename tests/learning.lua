local ns, wheel, cursor = ...

local usage = ns.NormalizeUsage({ WAVE = 4, ROAR = 2.8, HUG = -1, LOVE = '5',
    NO = math.huge, YES = 0 / 0, UNKNOWN = 9 })
assert(usage.WAVE == 4 and usage.ROAR == 2)
assert(not usage.HUG and not usage.LOVE and not usage.NO and not usage.YES and not usage.UNKNOWN)
assert(next(ns.NormalizeUsage(false)) == nil)

local slots = ns.NormalizeSlots(nil)
local learned = ns.LearnSlots(slots, {})
for index, token in ipairs(slots) do assert(learned[index] == token, 'No usage must preserve layout') end
learned = ns.LearnSlots(slots, { ROAR = 8, HUG = 5, WAVE = 5 })
assert(learned[1] == 'ROAR' and learned[2] == 'WAVE' and learned[3] == 'HUG')
local repeated = ns.LearnSlots(learned, { ROAR = 8, HUG = 5, WAVE = 5 })
for index, token in ipairs(learned) do assert(repeated[index] == token, 'Ties must remain stable') end
assert(#learned == #slots)
local seen = {}
for _, token in ipairs(learned) do assert(not seen[token]); seen[token] = true end
local remaining = {}
for index = 9, #learned do remaining[#remaining + 1] = learned[index] end
local nextIndex = 1
for _, token in ipairs(slots) do
    if token ~= 'ROAR' and token ~= 'HUG' and token ~= 'WAVE'
        and token ~= 'THANK' and token ~= 'CHEER' and token ~= 'LAUGH'
        and token ~= 'NOD' and token ~= 'NO' then
        assert(remaining[nextIndex] == token, 'Other pages must keep their relative order')
        nextIndex = nextIndex + 1
    end
end
slots[1] = 'ROAR'
learned = ns.LearnSlots(slots, { ROAR = 8 })
local topRoars, allRoars = 0, 0
for index, token in ipairs(learned) do
    if token == 'ROAR' then
        allRoars = allRoars + 1
        if index <= 8 then topRoars = topRoars + 1 end
    end
end
assert(topRoars == 1 and allRoars == 2 and #learned == #slots, 'Custom duplicates must not crowd the first page')

-- Exercise real selection, cancellation, API outcomes, reopening and persistence.
SlashCmdList.WHEELY('reset')
local blocked = false
C_ChatInfo = {
    InChatMessagingLockdown = function() return blocked end,
    PerformEmote = function() return false end,
}
cursor(500, 400)
Wheely:OnBinding('down')
for _ = 2, 4 do wheel:ChangePage(-1) end -- Page 4: ROAR is at the northwest position.
assert(wheel.page == 4)
local snapshot = table.concat(WheelyDB.slots, ',')
cursor(418, 482)
Wheely:OnBinding('up')
assert(WheelyDB.usage.ROAR == 1)
assert(table.concat(WheelyDB.slots, ',') == snapshot, 'Confirmation must not reorder the fading wheel')
Wheely:OnBinding('up'); assert(WheelyDB.usage.ROAR == 1, 'Count each confirmation once')
cursor(500, 400); Wheely:OnBinding('down')
assert(WheelyDB.slots[1] == 'ROAR', 'A used emote must be promoted on the next opening')
wheel:Hide(); Wheely:OnBinding('up')
assert(WheelyDB.usage.ROAR == 1, 'Cancellation must not count')
blocked = true; ns.PerformEmote('ROAR'); assert(WheelyDB.usage.ROAR == 1)
blocked = false; C_ChatInfo.PerformEmote = function() return true end
ns.PerformEmote('ROAR'); assert(WheelyDB.usage.ROAR == 1)
C_ChatInfo = nil; DoEmote = nil
ns.PerformEmote('ROAR'); assert(WheelyDB.usage.ROAR == 1)
local restoredUsage = ns.NormalizeUsage(WheelyDB.usage)
local restoredSlots = ns.LoadSlots(WheelyDB.slots, WheelyDB.layoutVersion)
assert(restoredUsage.ROAR == 1 and ns.LearnSlots(restoredSlots, restoredUsage)[1] == 'ROAR')
SlashCmdList.WHEELY('reset')
assert(next(WheelyDB.usage) == nil and WheelyDB.slots[1] == 'WAVE')
print('PASS: usage ranking, stable ties, duplicates, counting, cancellation, restrictions, persistence and reset')
