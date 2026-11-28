-- Run from the repository root: lua tests/run.lua (Lua 5.1).
local ns, calls, messages = {}, {}, {}
local x, y, scale, restricted = 500, 400, 1, false
local ui = assert(loadfile('tests/mocks/ui.lua'))()
local frames = ui.frames
function GetLocale() return 'deDE' end
function GetCursorPosition() return x, y end
function UnitExists(unit) assert(unit == 'mouseover'); return false end
UIParent = CreateFrame('Frame')
function UIParent:GetEffectiveScale() return scale end
UISpecialFrames, SlashCmdList = {}, {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) messages[#messages + 1] = message end }
C_ChatInfo = {
    InChatMessagingLockdown = function() return restricted end,
    PerformEmote = function(token) calls[#calls + 1] = token; return false end,
}
for _, file in ipairs({ 'Data', 'Learning', 'Geometry', 'Motion', 'Theme', 'Wheel', 'Core' }) do
    assert(loadfile('Wheely/' .. file .. '.lua'))('Wheely', ns)
end
local events = frames[#frames]
events.scripts.OnEvent(events, 'ADDON_LOADED', 'OtherAddon')
assert(not ns.ready)
WheelyDB = { slots = { 'KISS', 'INVALID', false } }
events.scripts.OnEvent(events, 'ADDON_LOADED', 'Wheely')
assert(ns.ready and WheelyDB.slots[1] == 'KISS' and WheelyDB.slots[2] == 'THANK' and WheelyDB.slots[3] == 'CHEER')
assert(#WheelyDB.slots == 96 and WheelyDB.slots[17] == 'HUG', 'Old settings must gain the new pages')
assert(ns.PageCount == 12 and #ns.Defaults % ns.SlotsPerPage == 0, 'Every page must be full')
assert(WheelyDB.slots[33] == 'HELLO' and WheelyDB.slots[96] == 'AGREE', 'New emotes must follow the old pages')
assert(WheelyDB.layoutVersion == 1)
local previousDefaults = {
    'WAVE', 'CHEER', 'LAUGH', 'THANK', 'BOW', 'DANCE', 'SHRUG', 'NO',
    'YES', 'SALUTE', 'CLAP', 'POINT', 'CRY', 'KISS', 'RUDE', 'SLEEP',
    'HUG', 'LOVE', 'SMILE', 'WINK', 'CHUCKLE', 'CONGRATULATE', 'WELCOME', 'FLIRT',
    'HELPME', 'FOLLOWME', 'WAIT', 'SORRY', 'BEG', 'ANGRY', 'BORED', 'ROAR',
}
local migrated = ns.LoadSlots(previousDefaults)
for i, token in ipairs(ns.Defaults) do assert(migrated[i] == token, 'Existing defaults must get the new order') end
local common = { 'WAVE', 'THANK', 'CHEER', 'LAUGH', 'NOD', 'NO', 'SALUTE', 'APOLOGIZE' }
for i, token in ipairs(common) do assert(migrated[i] == token) end
previousDefaults[4] = 'KISS'
migrated = ns.LoadSlots(previousDefaults)
assert(migrated[2] == 'KISS', 'Custom assignments must move with their slots')
local reloaded = ns.LoadSlots(migrated, 1)
for i, token in ipairs(migrated) do assert(reloaded[i] == token, 'Migration must run only once') end

-- A 32-slot installation keeps its learned/custom layout; new emotes are appended.
local installed = {}
for i = 1, 32 do installed[i] = ns.Defaults[33 - i] end
installed[5] = 'KISS'
local extended = ns.LoadSlots(installed, 1)
for i = 1, 32 do assert(extended[i] == installed[i], 'Existing slots must stay where they are') end
for i = 33, #ns.Defaults do assert(extended[i] == ns.Defaults[i], 'New emotes must be appended in order') end
SlashCmdList.WHEELY('reset')
local g, w = ns.Geometry, ns.Wheel
local readyMessageCount = #messages
for i = 1, 8 do
    local dx, dy = g.Offset(i)
    assert(g.Sector(dx, dy) == i, 'Incorrect sector ' .. i)
end
assert(g.Sector(0, 0) == nil and g.Sector(40, 0) == nil and g.Sector(193, 0) == nil)
assert(g.Sector(0.001, 100) == 1 and g.Sector(-0.001, 100) == 1)
local cx, cy = g.ClampCenter(0, 800, 1000, 800)
assert(cx == 184 and cy == 616)
cx, cy = g.ClampCenter(0, 0, 200, 100)
assert(cx == 100 and cy == 50)
Wheely:OnBinding('down'); Wheely:OnBinding('up')
assert(not w:IsShown() and #calls == 0, 'Unmoved release must cancel')
Wheely:OnBinding('down'); y = 516
Wheely:OnBinding('down'); Wheely:OnBinding('up')
assert(calls[1] == 'WAVE', 'Repeated down must not relocate wheel')
Wheely:OnBinding('up'); assert(#calls == 1)
x, y, scale = 1000, 800, 2
Wheely:OnBinding('down')
local expectedToken = WheelyDB.slots[3]
x = 1232; Wheely:OnBinding('up')
assert(calls[2] == expectedToken, 'UI scale must be applied')
x, y, scale = 0, 0, 1
Wheely:OnBinding('down'); Wheely:OnBinding('up')
assert(#calls == 2, 'Opening at an edge must not auto-select')
x, y = 500, 400
Wheely:Toggle(); y = 516; w.scripts.OnMouseUp(w, 'RightButton')
Wheely:OnBinding('up'); assert(#calls == 2 and w:IsShown() and w.page == 2)
for expectedPage = 3, ns.PageCount do
    w.scripts.OnMouseUp(w, 'RightButton')
    assert(w.page == expectedPage and w:IsShown() and #calls == 2)
end
w.scripts.OnMouseUp(w, 'RightButton')
assert(w.page == 1 and w:IsShown() and #calls == 2)
w:Hide()
Wheely:Toggle(); expectedToken = WheelyDB.slots[3]
x = 616; w.scripts.OnMouseUp(w, 'LeftButton')
assert(calls[3] == expectedToken)
assert(#messages == readyMessageCount, 'Successful emotes returning false must not show an error')
x, y = 500, 400
Wheely:OnBinding('down'); y = 516; w:Hide(); Wheely:OnBinding('up')
assert(#calls == 3 and UISpecialFrames[1] == 'WheelyWheel')
Wheely:Toggle(); w.scripts.OnEvent(w, 'UI_SCALE_CHANGED'); assert(not w:IsShown())
SlashCmdList.WHEELY(' SET 1 kiss '); assert(WheelyDB.slots[1] == 'KISS')
SlashCmdList.WHEELY('set 97 WAVE'); SlashCmdList.WHEELY('set 0 WAVE')
SlashCmdList.WHEELY('set 1 UNKNOWN')
assert(WheelyDB.slots[1] == 'KISS')
restricted = true; ns.PerformEmote('WAVE'); assert(#calls == 3)
assert(messages[#messages]:find(ns.Text.restricted, 1, true))
restricted = false; C_ChatInfo.PerformEmote = function() return true end
local messageCount = #messages
ns.PerformEmote('WAVE')
assert(#messages == messageCount + 1 and messages[#messages]:find(ns.Text.restricted, 1, true))
C_ChatInfo = nil; DoEmote = function(token) calls[#calls + 1] = token end
messageCount = #messages
ns.PerformEmote('BOW'); assert(calls[4] == 'BOW' and #messages == messageCount)
DoEmote = function() return false end
ns.PerformEmote('BOW'); assert(#messages == messageCount)
DoEmote = function() return true end
ns.PerformEmote('BOW')
assert(#messages == messageCount + 1 and messages[#messages]:find(ns.Text.restricted, 1, true))
DoEmote = nil; ns.PerformEmote('BOW')
assert(messages[#messages]:find(ns.Text.unavailable, 1, true))

-- Every page must resolve its own slots on release, including wraparound.
C_ChatInfo = { PerformEmote = function(token) calls[#calls + 1] = token; return false end }
for page = 1, ns.PageCount do
    x, y = 500, 400
    Wheely:OnBinding('down')
    assert(w.page == 1, 'Each opening starts on the first page')
    for _ = 2, page do w.scripts.OnMouseWheel(w, -1) end
    y = 516
    Wheely:OnBinding('up')
    assert(calls[#calls] == WheelyDB.slots[(page - 1) * 8 + 1])
    assert(not w:IsShown() and not w.held, 'Input must stop immediately while fading out')
end
Wheely:Toggle(); w:ChangePage(1); assert(w.page == ns.PageCount)
w:ChangePage(-1); assert(w.page == 1)
w:Hide(); w:ChangePage(-1); assert(w.page == 1)
SlashCmdList.WHEELY('set 96 HUG'); assert(WheelyDB.slots[96] == 'HUG')
SlashCmdList.WHEELY('reset'); assert(WheelyDB.slots[96] == 'AGREE')
local seen = {}
for _, token in ipairs(ns.Defaults) do
    assert(ns.Emotes[token] and not seen[token], 'Defaults must contain unique valid emotes')
    seen[token] = true
end

assert(loadfile('tests/motion.lua'))(ns)
assert(loadfile('tests/theme.lua'))(ns)
assert(loadfile('tests/learning.lua'))(ns, w, function(cx, cy) x, y = cx, cy end)
C_ChatInfo = { PerformEmote = function(token) calls[#calls + 1] = token; return false end }
x, y = 500, 400
Wheely:OnBinding('down')
local beforePageClick = #calls
w.scripts.OnMouseUp(w, 'RightButton')
assert(w:IsShown() and w.held and w.page == 2 and #calls == beforePageClick)
expectedToken = WheelyDB.slots[9]
y = 516
Wheely:OnBinding('up')
assert(calls[#calls] == expectedToken and #calls == beforePageClick + 1 and not w:IsShown())
assert(WheelyDB.usage[expectedToken] == 1, 'Right click must only navigate; release confirms the new page')
assert(loadfile('tests/emotes.lua'))(ns, events)
assert(loadfile('tests/targeting.lua'))(ns, w, function(cx, cy) x, y = cx, cy end)
assert(loadfile('tests/performance.lua'))(ns, w, function(cx, cy) x, y = cx, cy end, ui)
assert(loadfile('tests/toc.lua'))('Wheely/Wheely.toc')
print('PASS: geometry, initialization, hold/release, scale, edges, clicks, cancellation, settings, API restrictions')
print('PASS: settings migration, 96 emotes, page selection/wraparound, native animations')
