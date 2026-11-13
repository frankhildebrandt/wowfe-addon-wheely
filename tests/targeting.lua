local ns, wheel, cursor = ...
NameUtil = assert(loadfile('tests/fixtures/forever-name-util.lua'))()
local exists, name, surname, identitySecret, chatBlocked = false, nil, nil, false, false
local isPlayer = true
local namesRead, calls = 0, {}
local secret = setmetatable({}, {
    __concat = function() error('Secret must never be concatenated') end,
    __tostring = function() error('Secret must never be formatted') end,
})
function UnitExists(unit) assert(unit == 'mouseover'); return exists end
function UnitFullName(unit)
    assert(unit == 'mouseover')
    assert(isPlayer, 'NPC capture must not read UnitFullName or append a server name')
    namesRead = namesRead + 1
    return name, surname
end
function UnitIsPlayer(unit) assert(unit == 'mouseover'); return isPlayer end
function UnitName(unit)
    assert(unit == 'mouseover' and not isPlayer)
    namesRead = namesRead + 1
    return name, 'IgnoredServerComponent'
end
function issecretvalue(value) return rawequal(value, secret) end
C_Secrets = { ShouldUnitIdentityBeSecret = function(unit)
    assert(unit == 'mouseover'); return identitySecret
end }
C_ChatInfo = {
    InChatMessagingLockdown = function() return chatBlocked end,
    PerformEmote = function(token, target) calls[#calls + 1] = { token = token, target = target }; return false end,
}
local function Open()
    cursor(500, 400)
    Wheely:OnBinding('down')
end
local function Confirm()
    cursor(500, 516)
    Wheely:OnBinding('up')
end
SlashCmdList.WHEELY('reset')
exists, name, surname = true, 'Azazel', 'Malak'
Open()
assert(wheel.targetName == 'Azazel Malak')
-- The pointer leaves the unit while selecting; page changes keep the snapshot.
exists, name, surname = true, 'SomeoneElse', nil
wheel.scripts.OnMouseUp(wheel, 'RightButton')
Confirm()
assert(calls[1].target == 'Azazel Malak' and #calls == 1)
assert(not wheel.targetName and not wheel.targetUnavailable)

name, surname, isPlayer = 'Schankwirt Daniels', 'ServerMustNotBeAppended', false
Open(); Confirm(); assert(calls[2].target == 'Schankwirt Daniels')
isPlayer = true
name, surname = 'LocalPlayer', ''
Open(); Confirm(); assert(calls[3].target == 'LocalPlayer')
exists = false
Open(); Confirm(); assert(calls[4].target == nil, 'No mouseover must retain the API default target')

exists, name, surname = true, 'OldTarget', nil
Open(); wheel:Hide(); Wheely:OnBinding('up'); assert(#calls == 4)
exists = false
Open(); Confirm(); assert(calls[5].target == nil, 'Cancellation must not leak a cached target')

exists, identitySecret = true, true
local beforeRead = namesRead
Open(); Confirm()
assert(namesRead == beforeRead and #calls == 5, 'Known restricted identities must not be read or targeted')
identitySecret, name = false, secret
Open(); Confirm(); assert(#calls == 5, 'Secret names must not fall back to another target')
name, surname = 'Azazel', secret
Open(); Confirm(); assert(#calls == 5, 'Secret surnames must not be concatenated')
name, surname = nil, nil
Open(); Confirm(); assert(#calls == 5, 'An existing but unreadable mouseover must cancel')
name, surname = '', ''
Open(); Confirm(); assert(#calls == 5)

name, surname, chatBlocked = 'Azazel', nil, true
Open(); Confirm(); assert(#calls == 5, 'Chat restrictions still apply with an explicit target')
chatBlocked, C_Secrets, issecretvalue = false, nil, nil
Open(); Confirm(); assert(calls[6].target == 'Azazel')
C_ChatInfo = nil
DoEmote = function(token, target) calls[#calls + 1] = { token = token, target = target }; return false end
Open(); Confirm(); assert(calls[7].target == 'Azazel', 'Legacy emote fallback must receive the target too')
surname, NameUtil = 'Malak', nil
Open(); Confirm(); assert(#calls == 7, 'Missing Forever formatter must not silently choose another target')
isPlayer, name = false, 'Kobold'
Open(); Confirm(); assert(calls[8].target == 'Kobold', 'NPCs must not depend on the player-name formatter')
issecretvalue = function(value) return rawequal(value, secret) end
name = secret
Open(); Confirm(); assert(#calls == 8, 'Unreadable NPC names must not fall back to the selected target')
assert(namesRead > 0)
print('PASS: mouseover snapshot, Forever surnames, NPCs, default targets, page changes, cancellation and secret guards')
