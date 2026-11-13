local _, ns = ...
local german = GetLocale() == "deDE"

ns.Text = german and {
    hold = "Emote-Ring (halten)", toggle = "Emote-Ring (umschalten)",
    title = "WHEELY", cancel = "Abbrechen", hint = "Richtung wählen",
    release = "Loslassen: Emote", click = "Linksklick: Emote",
    dismiss = "Rechtsklick: weiter · Mitte / Esc: abbrechen",
    page = "%d/%d · Mausrad",
    ready = "Bereit. Taste unter Optionen → Tastaturbelegung → Wheely festlegen. /wheely help",
    help = "/wheely: lernender Ring (Mausrad: Seite) | /wheely list: Emotes | /wheely set 1–32 TOKEN: Platz ändern | /wheely reset: Belegung + Lernzähler löschen",
    invalid = "Ungültige Eingabe. /wheely help oder /wheely list",
    saved = "Emote-Ring gespeichert.",
    restricted = "Emotes sind durch den Client momentan gesperrt. Bitte später erneut versuchen.",
    unavailable = "Die Emote-Funktion ist in diesem Client nicht verfügbar.",
    textOnly = " · nur Chattext",
} or {
    hold = "Emote wheel (hold)", toggle = "Emote wheel (toggle)",
    title = "WHEELY", cancel = "Cancel", hint = "Choose a direction",
    release = "Release: emote", click = "Left click: emote",
    dismiss = "Right click: next · center / Esc: cancel",
    page = "%d/%d · scroll",
    ready = "Ready. Choose a key in Options → Key Bindings → Wheely. /wheely help",
    help = "/wheely: adaptive wheel (scroll: page) | /wheely list: emotes | /wheely set 1–32 TOKEN: change slot | /wheely reset: clear layout + usage",
    invalid = "Invalid input. /wheely help or /wheely list",
    saved = "Emote wheel saved.",
    restricted = "Emotes are currently restricted by the client. Please try again later.",
    unavailable = "The emote API is unavailable in this client.",
    textOnly = " · chat text only",
}

ns.SlotsPerPage = 8
ns.Defaults = {
    "WAVE", "THANK", "CHEER", "LAUGH", "NOD", "NO", "SALUTE", "APOLOGIZE",
    "BOW", "DANCE", "CLAP", "POINT", "CRY", "KISS", "RUDE", "SLEEP",
    "HUG", "LOVE", "SMILE", "WINK", "CHUCKLE", "CONGRATULATE", "WELCOME", "FLIRT",
    "HELPME", "FOLLOW", "WAIT", "SHRUG", "BEG", "ANGRY", "BORED", "ROAR",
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
