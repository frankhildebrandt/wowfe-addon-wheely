local _, ns = ...
local german = GetLocale() == "deDE"

ns.Text = german and {
    hold = "Emote-Ring (halten)", toggle = "Emote-Ring (umschalten)",
    title = "WHEELY", page = "%d/%d",
    ready = "Bereit. Taste unter Optionen → Tastaturbelegung → Wheely festlegen. /wheely help",
    help = "/wheely: lernender Ring (Mausrad: Seite) | /wheely list: Emotes | /wheely set 1–96 TOKEN: Platz ändern | /wheely reset: Belegung + Lernzähler löschen",
    invalid = "Ungültige Eingabe. /wheely help oder /wheely list",
    saved = "Emote-Ring gespeichert.",
    restricted = "Emotes sind durch den Client momentan gesperrt. Bitte später erneut versuchen.",
    unavailable = "Die Emote-Funktion ist in diesem Client nicht verfügbar.",
    targetUnavailable = "Das Mouseover-Ziel ist nicht lesbar. Emote abgebrochen.",
    textOnly = " · nur Chattext",
} or {
    hold = "Emote wheel (hold)", toggle = "Emote wheel (toggle)",
    title = "WHEELY", page = "%d/%d",
    ready = "Ready. Choose a key in Options → Key Bindings → Wheely. /wheely help",
    help = "/wheely: adaptive wheel (scroll: page) | /wheely list: emotes | /wheely set 1–96 TOKEN: change slot | /wheely reset: clear layout + usage",
    invalid = "Invalid input. /wheely help or /wheely list",
    saved = "Emote wheel saved.",
    restricted = "Emotes are currently restricted by the client. Please try again later.",
    unavailable = "The emote API is unavailable in this client.",
    targetUnavailable = "The mouseover target is not readable. Emote cancelled.",
    textOnly = " · chat text only",
}

ns.SlotsPerPage = 8
ns.Defaults = {
    "WAVE", "THANK", "CHEER", "LAUGH", "NOD", "NO", "SALUTE", "APOLOGIZE",
    "BOW", "DANCE", "CLAP", "POINT", "CRY", "KISS", "RUDE", "SLEEP",
    "HUG", "LOVE", "SMILE", "WINK", "CHUCKLE", "CONGRATULATE", "WELCOME", "FLIRT",
    "HELPME", "FOLLOW", "WAIT", "SHRUG", "BEG", "ANGRY", "BORED", "ROAR",
    -- Added in 0.7.0; existing installations receive them after their own 32 slots.
    "HELLO", "BYE", "GREET", "HAIL", "APPLAUD", "GOLFCLAP", "COMMEND", "YW",
    "INCOMING", "CHARGE", "FLEE", "ATTACKMYTARGET", "OPENFIRE", "HEALME", "OOM", "VICTORY",
    "SIT", "KNEEL", "LAYDOWN", "PRAY", "SURRENDER", "CURTSEY", "PLEAD", "GROVEL",
    "GIGGLE", "CACKLE", "GUFFAW", "ROFL", "GLOAT", "JOKE", "CHICKEN", "TAUNT",
    "TALK", "TALKEX", "TALKQ", "SHOUT", "SING", "VIOLIN", "RASP", "INSULT",
    "CONFUSED", "CURIOUS", "PONDER", "PUZZLE", "BOGGLE", "LOST", "DOUBT", "OOPS",
    "SHY", "BASHFUL", "BLUSH", "GASP", "WHOA", "MOURN", "MERCY", "BOOP",
    "EAT", "DRINK", "FLEX", "GROWL", "BLAME", "OBJECT", "DISAGREE", "AGREE",
}
ns.PageCount = #ns.Defaults / ns.SlotsPerPage
-- Canonical token, German/English labels, icon, EmotesText.EmoteID (Forever 1.60.1.70938).
local definitions = {
    { "WAVE", "Winken", "Wave", "INV_Gauntlets_05", 3 },
    { "CHEER", "Jubeln", "Cheer", "Spell_Holy_BlessingOfStrength", 4 },
    { "LAUGH", "Lachen", "Laugh", "INV_Misc_Toy_07", 11 },
    { "THANK", "Danke", "Thank", "INV_ValentinesCandy", 1 },
    { "BOW", "Verbeugen", "Bow", "INV_Misc_Cape_18", 2 },
    { "DANCE", "Tanzen", "Dance", "INV_Misc_Drum_01", 10 },
    { "SHRUG", "Achselzucken", "Shrug", "INV_Misc_QuestionMark", 6 },
    { "NO", "Nein", "No", "Spell_Shadow_SacrificialShield", 274 },
    { "NOD", "Nicken", "Nod", "Spell_Holy_BlessingOfProtection", 273 },
    { "SALUTE", "Salutieren", "Salute", "INV_Helmet_03", 66 },
    { "CLAP", "Applaus", "Clap", "INV_Gauntlets_06", 21 },
    { "POINT", "Zeigen", "Point", "Ability_Tracking", 25 },
    { "CRY", "Weinen", "Cry", "Spell_Frost_FrostNova", 18 },
    { "KISS", "Kuss", "Kiss", "INV_ValentinesCard01", 17 },
    { "RUDE", "Unhöflich", "Rude", "Ability_Rogue_FeignDeath", 14 },
    { "SLEEP", "Schlafen", "Sleep", "Spell_Nature_Sleep", 12 },
    { "HUG", "Umarmen", "Hug", "INV_Misc_Toy_04", 0 },
    { "LOVE", "Liebe", "Love", "INV_ValentinesCard01", 0 },
    { "SMILE", "Lächeln", "Smile", "INV_Misc_Toy_07", 0 },
    { "WINK", "Zwinkern", "Wink", "Ability_Hunter_EagleEye", 0 },
    { "CHUCKLE", "Schmunzeln", "Chuckle", "INV_Misc_Toy_07", 11 },
    { "CONGRATULATE", "Gratulieren", "Congratulate", "Spell_Holy_BlessingOfStrength", 5 },
    { "WELCOME", "Willkommen", "Welcome", "INV_Misc_Cape_18", 1 },
    { "FLIRT", "Flirten", "Flirt", "INV_ValentinesCandy", 24 },
    { "HELPME", "Hilfe!", "Help me!", "Spell_Holy_FlashHeal", 22 },
    { "FOLLOW", "Folgt mir!", "Follow me!", "Ability_Tracking", 1 },
    { "WAIT", "Warten", "Wait", "INV_Misc_PocketWatch_01", 1 },
    { "APOLOGIZE", "Entschuldigen", "Sorry", "INV_Misc_Cape_18", 0 },
    { "BEG", "Bitten", "Beg", "INV_Gauntlets_05", 20 },
    { "ANGRY", "Wütend", "Angry", "Spell_Shadow_UnholyFrenzy", 14 },
    { "BORED", "Langweilen", "Bored", "Spell_Nature_Sleep", 0 },
    { "ROAR", "Brüllen", "Roar", "Ability_Druid_ChallangingRoar", 15 },
    { "HELLO", "Hallo", "Hello", "INV_Gauntlets_05", 3 },
    { "BYE", "Tschüss", "Bye", "INV_Gauntlets_04", 3 },
    { "GREET", "Grüßen", "Greet", "INV_Misc_Cape_18", 3 },
    { "HAIL", "Ehrengruß", "Hail", "INV_Helmet_03", 3 },
    { "APPLAUD", "Beifall", "Applaud", "INV_Gauntlets_06", 21 },
    { "GOLFCLAP", "Golfapplaus", "Golf clap", "INV_Gauntlets_03", 21 },
    { "COMMEND", "Loben", "Commend", "Spell_Holy_HolyBolt", 21 },
    { "YW", "Gern geschehen", "You're welcome", "INV_ValentinesCandy", 1 },
    { "INCOMING", "Feinde!", "Incoming!", "Ability_Warrior_BattleShout", 22 },
    { "CHARGE", "Angriff!", "Charge!", "Ability_Warrior_Charge", 25 },
    { "FLEE", "Flieht!", "Flee!", "Ability_Rogue_Sprint", 22 },
    { "ATTACKMYTARGET", "Mein Ziel!", "Attack target!", "Ability_Hunter_SniperShot", 15 },
    { "OPENFIRE", "Feuer frei!", "Open fire!", "Spell_Fire_Fireball02", 25 },
    { "HEALME", "Heilt mich!", "Heal me!", "Spell_Holy_Heal", 1 },
    { "OOM", "Kein Mana!", "Out of mana!", "Spell_Shadow_ManaBurn", 1 },
    { "VICTORY", "Sieg", "Victory", "INV_Banner_01", 4 },
    { "SIT", "Sitzen", "Sit", "INV_Misc_Bag_08", 13 },
    { "KNEEL", "Knien", "Kneel", "Spell_Holy_SealOfSacrifice", 68 },
    { "LAYDOWN", "Hinlegen", "Lie down", "Spell_Nature_Sleep", 12 },
    { "PRAY", "Beten", "Pray", "Spell_Holy_PrayerOfHealing", 16 },
    { "SURRENDER", "Ergeben", "Surrender", "Ability_Warrior_Disarm", 20 },
    { "CURTSEY", "Knicksen", "Curtsey", "INV_Misc_Cape_18", 2 },
    { "PLEAD", "Flehen", "Plead", "Spell_Holy_Restoration", 20 },
    { "GROVEL", "Kriechen", "Grovel", "Ability_Rogue_FeignDeath", 20 },
    { "GIGGLE", "Kichern", "Giggle", "INV_Misc_Toy_07", 11 },
    { "CACKLE", "Hämisch lachen", "Cackle", "Spell_Shadow_DeathScream", 11 },
    { "GUFFAW", "Grölen", "Guffaw", "INV_Misc_Toy_07", 11 },
    { "ROFL", "Totlachen", "ROFL", "INV_Misc_Toy_07", 11 },
    { "GLOAT", "Schadenfreude", "Gloat", "Spell_Shadow_Charm", 11 },
    { "JOKE", "Witz", "Joke", "INV_Misc_Note_01", 1 },
    { "CHICKEN", "Feigling", "Chicken", "Spell_Magic_PolymorphChicken", 19 },
    { "TAUNT", "Verspotten", "Taunt", "Spell_Nature_Reincarnation", 19 },
    { "TALK", "Reden", "Talk", "INV_Misc_Book_09", 1 },
    { "TALKEX", "Aufgeregt", "Exclaim", "INV_Misc_Book_09", 5 },
    { "TALKQ", "Fragen", "Question", "INV_Misc_QuestionMark", 6 },
    { "SHOUT", "Rufen", "Shout", "Ability_Warrior_BattleShout", 22 },
    { "SING", "Singen", "Sing", "INV_Misc_Drum_01", 1 },
    { "VIOLIN", "Geige", "Violin", "INV_Misc_Drum_02", 18 },
    { "RASP", "Zunge zeigen", "Raspberry", "Ability_Rogue_FeignDeath", 14 },
    { "INSULT", "Beleidigen", "Insult", "Spell_Shadow_UnholyFrenzy", 14 },
    { "CONFUSED", "Verwirrt", "Confused", "INV_Misc_QuestionMark", 6 },
    { "CURIOUS", "Neugierig", "Curious", "INV_Misc_Spyglass_02", 6 },
    { "PONDER", "Grübeln", "Ponder", "Spell_Holy_MindVision", 6 },
    { "PUZZLE", "Rätseln", "Puzzled", "INV_Misc_QuestionMark", 6 },
    { "BOGGLE", "Fassungslos", "Boggle", "Spell_Arcane_Blink", 6 },
    { "LOST", "Verlaufen", "Lost", "INV_Misc_Map_01", 6 },
    { "DOUBT", "Zweifeln", "Doubt", "Spell_Shadow_SacrificialShield", 274 },
    { "OOPS", "Hoppla", "Oops", "INV_Misc_Bone_HumanSkull_01", 6 },
    { "SHY", "Schüchtern", "Shy", "INV_ValentinesCard01", 24 },
    { "BASHFUL", "Verlegen", "Bashful", "INV_ValentinesCandy", 24 },
    { "BLUSH", "Erröten", "Blush", "INV_ValentinesCard01", 24 },
    { "GASP", "Keuchen", "Gasp", "Spell_Shadow_PsychicScream", 5 },
    { "WHOA", "Wow!", "Whoa", "Spell_Holy_BlessingOfStrength", 5 },
    { "MOURN", "Trauern", "Mourn", "Spell_Frost_FrostNova", 18 },
    { "MERCY", "Gnade", "Mercy", "Spell_Holy_SealOfWisdom", 20 },
    { "BOOP", "Stupsen", "Boop", "INV_Misc_Toy_04", 25 },
    { "EAT", "Essen", "Eat", "INV_Misc_Fork&Knife", 7 },
    { "DRINK", "Trinken", "Drink", "INV_Drink_05", 7 },
    { "FLEX", "Muskeln", "Flex", "Ability_Warrior_Rampage", 23 },
    { "GROWL", "Knurren", "Growl", "Ability_Racial_Cannibalize", 15 },
    { "BLAME", "Beschuldigen", "Blame", "Ability_Tracking", 25 },
    { "OBJECT", "Einspruch", "Object", "Spell_Holy_Silence", 25 },
    { "DISAGREE", "Widersprechen", "Disagree", "Spell_Shadow_SacrificialShield", 274 },
    { "AGREE", "Zustimmen", "Agree", "Spell_Holy_BlessingOfProtection", 0 },
}

ns.Emotes, ns.EmoteOrder = {}, {}
for _, definition in ipairs(definitions) do
    local token = definition[1]
    ns.Emotes[token] = {
        label = german and definition[2] or definition[3],
        icon = "Interface\\Icons\\" .. definition[4],
        animationID = definition[5],
        animated = definition[5] ~= 0,
    }
    ns.EmoteOrder[#ns.EmoteOrder + 1] = token
end

local aliases = { YES = "NOD", SORRY = "APOLOGIZE", FOLLOWME = "FOLLOW" }

-- Accept old saved tokens and slash aliases, but call the API with canonical tokens.
function ns.CanonicalToken(token)
    if type(token) ~= "string" then return nil end
    return aliases[token] or token
end

function ns.NormalizeSlots(saved)
    local slots = {}
    for index, default in ipairs(ns.Defaults) do
        local token = ns.CanonicalToken(type(saved) == "table" and saved[index] or nil)
        slots[index] = ns.Emotes[token] and token or default
    end
    return slots
end

-- Move existing slots once, preserving custom assignments in the new layout.
function ns.LoadSlots(saved, layoutVersion)
    if layoutVersion == 1 then return ns.NormalizeSlots(saved) end
    local previousOrder = {
        1, 4, 2, 3, 9, 8, 10, 28,
        5, 6, 11, 12, 13, 14, 15, 16,
        17, 18, 19, 20, 21, 22, 23, 24,
        25, 26, 27, 7, 29, 30, 31, 32,
    }
    local reordered = {}
    if type(saved) == "table" then
        for index, previous in ipairs(previousOrder) do reordered[index] = saved[previous] end
    end
    return ns.NormalizeSlots(reordered)
end
