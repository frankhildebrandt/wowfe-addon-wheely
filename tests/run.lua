-- Run from the repository root: lua tests/run.lua (Lua 5.1).
local ns, frames, calls, messages = {}, {}, {}, {}
local x, y, scale, restricted = 500, 400, 1, false
local function noop() end
local function region()
    local methods = {}
    for _, method in ipairs({ 'SetPoint', 'SetWidth', 'SetJustifyH', 'SetWordWrap',
        'SetShadowColor', 'SetShadowOffset', 'SetText', 'SetTextColor', 'SetSize',
        'SetTexture', 'SetVertexColor', 'SetBlendMode', 'SetAlpha', 'SetShown' }) do
        methods[method] = noop
    end
    return setmetatable({}, { __index = function(_, method)
        assert(methods[method], 'Unexpected region method: ' .. method)
        return methods[method]
    end })
end
function CreateFrame(_, name)
    local f = { scripts = {}, shown = true }
    function f:SetScript(event, callback) self.scripts[event] = callback end
    function f:Show() self.shown = true end
    function f:IsShown() return self.shown end
    function f:Hide()
        local wasShown = self.shown
        self.shown = false
        if wasShown and self.scripts.OnHide then self.scripts.OnHide(self) end
    end
    function f:CreateTexture() return region() end
    function f:CreateFontString() return region() end
    function f:GetEffectiveScale() return scale end
    function f:GetWidth() return 1000 end
    function f:GetHeight() return 800 end
    function f:SetAlpha(alpha) self.alpha = alpha end
    for _, method in ipairs({ 'SetAllPoints', 'SetFrameStrata', 'EnableMouse', 'SetSize',
        'SetPoint', 'SetBackdrop', 'SetBackdropColor', 'SetBackdropBorderColor', 'EnableMouseWheel',
        'ClearAllPoints', 'RegisterEvent', 'UnregisterEvent' }) do f[method] = noop end
    frames[#frames + 1] = f
    if name then _G[name] = f end
    return f
end
function GetLocale() return 'deDE' end
function GetCursorPosition() return x, y end
function UnitExists(unit) assert(unit == 'mouseover'); return false end
UIParent = CreateFrame('Frame')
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
assert(#WheelyDB.slots == 32 and WheelyDB.slots[17] == 'HUG', 'Old settings must gain the new pages')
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
for expectedPage = 3, 4 do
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
SlashCmdList.WHEELY('set 33 WAVE'); SlashCmdList.WHEELY('set 0 WAVE')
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
Wheely:Toggle(); w:ChangePage(1); assert(w.page == 4)
w:ChangePage(-1); assert(w.page == 1)
w:Hide(); w:ChangePage(-1); assert(w.page == 1)
SlashCmdList.WHEELY('set 32 HUG'); assert(WheelyDB.slots[32] == 'HUG')
SlashCmdList.WHEELY('reset'); assert(WheelyDB.slots[32] == 'ROAR')
local seen = {}
for _, token in ipairs(ns.Defaults) do
    assert(ns.Emotes[token] and not seen[token], 'Defaults must contain unique valid emotes')
    seen[token] = true
end

-- Test timing, interruption and cleanup independently of game rendering.
local visual = CreateFrame('Frame')
local expansion
local motion = ns.CreateMotion(visual, function(value) expansion = value end)
assert(not visual:IsShown() and visual.alpha == 0)
motion:To(1); assert(visual:IsShown() and visual.alpha == 0)
motion:Update(0.08); assert(visual.alpha > 0 and visual.alpha < 1 and expansion < 1)
motion:To(0)
local interruptedAlpha = visual.alpha
motion:Update(0.03); assert(visual.alpha < interruptedAlpha)
interruptedAlpha = visual.alpha
motion:To(1); assert(visual.alpha == interruptedAlpha, 'Reopening must not jump in opacity')
motion:Update(1); assert(visual.alpha == 1 and expansion == 1 and not visual.scripts.OnUpdate)
motion:To(0); motion:Update(1)
assert(not visual:IsShown() and visual.alpha == 0 and not visual.scripts.OnUpdate)
motion:To(1); motion:Finish(); assert(not visual:IsShown() and not visual.scripts.OnUpdate)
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
print('PASS: geometry, initialization, hold/release, scale, edges, clicks, cancellation, settings, API restrictions')
print('PASS: settings migration, 32 emotes, page selection/wraparound, animation timing and interruptions')
