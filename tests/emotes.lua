local ns, events = ...
local clientTokens = assert(loadfile('tests/fixtures/forever-emotes.lua'))()
local clientData = assert(loadfile('tests/fixtures/forever-emote-data.lua'))()
local count = 0
for token in pairs(ns.Emotes) do
    assert(clientTokens[token], 'Not a canonical Forever emote: ' .. token)
    local data = clientData[token]
    assert(data and data.textVariants > 0, 'Missing Forever client data or chat text: ' .. token)
    assert(ns.Emotes[token].animationID == data.animation)
    assert(ns.Emotes[token].animated == (data.animation ~= 0))
    count = count + 1
end
assert(count == 96 and #ns.EmoteOrder == 96)
local clientIcons = assert(loadfile('tests/fixtures/forever-icons.lua'))()
for token, emote in pairs(ns.Emotes) do
    local name = emote.icon:match('^Interface\\Icons\\(.+)$')
    assert(name and clientIcons[name:lower()], 'Icon not shipped with Forever: ' .. token)
end
local textOnly ={ HUG = true, LOVE = true, SMILE = true, WINK = true, APOLOGIZE = true, BORED = true, AGREE = true }
for token, emote in pairs(ns.Emotes) do
    assert(emote.animated == not textOnly[token], 'Incorrect text-only classification: ' .. token)
end

-- Repair legacy aliases wherever learning or customization moved them.
WheelyDB = {
    slots = { [2] = 'YES', [18] = 'SORRY', [31] = 'FOLLOWME' },
    layoutVersion = 1,
    usage = { YES = 5, NOD = 2, SORRY = 3, APOLOGIZE = 4, FOLLOWME = 9, FOLLOW = 1 },
}
events.scripts.OnEvent(events, 'ADDON_LOADED', 'Wheely')
assert(WheelyDB.slots[2] == 'NOD' and WheelyDB.slots[18] == 'APOLOGIZE' and WheelyDB.slots[31] == 'FOLLOW')
assert(WheelyDB.usage.NOD == 7 and WheelyDB.usage.APOLOGIZE == 7 and WheelyDB.usage.FOLLOW == 10)
assert(not WheelyDB.usage.YES and not WheelyDB.usage.SORRY and not WheelyDB.usage.FOLLOWME)
events.scripts.OnEvent(events, 'ADDON_LOADED', 'Wheely')
assert(WheelyDB.usage.NOD == 7 and WheelyDB.usage.FOLLOW == 10, 'Migration must not count twice')

local calls = {}
C_ChatInfo = { PerformEmote = function(token)
    assert(clientTokens[token], 'The emote API must receive a canonical token')
    calls[#calls + 1] = token
    return false
end }
for _, token in ipairs(ns.EmoteOrder) do ns.PerformEmote(token) end
assert(#calls == 96)
ns.PerformEmote('YES'); assert(calls[#calls] == 'NOD')
ns.PerformEmote('SORRY'); assert(calls[#calls] == 'APOLOGIZE')
ns.PerformEmote('FOLLOWME'); assert(calls[#calls] == 'FOLLOW')
ns.PerformEmote('UNKNOWN'); ns.PerformEmote(nil); ns.PerformEmote({})
assert(#calls == 99, 'Invalid tokens must never reach the client API')
SlashCmdList.WHEELY('set 1 YES'); assert(WheelyDB.slots[1] == 'NOD')
SlashCmdList.WHEELY('set 1 FOLLOWME'); assert(WheelyDB.slots[1] == 'FOLLOW')
SlashCmdList.WHEELY('set 1 SORRY'); assert(WheelyDB.slots[1] == 'APOLOGIZE')
print('PASS: canonical Forever catalog, alias migration, merged usage, API dispatch and slash aliases')
