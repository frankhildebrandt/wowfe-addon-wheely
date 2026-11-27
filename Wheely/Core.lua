local addonName, ns = ...
local text, wheel = ns.Text, ns.Wheel
Wheely = {}
BINDING_HEADER_WHEELY = "Wheely"
BINDING_NAME_WHEELY_HOLD = text.hold
BINDING_NAME_WHEELY_TOGGLE = text.toggle

local function Message(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cfff2c15bWheely:|r " .. message)
end

-- Snapshot the mouseover before the wheel intercepts mouse input.
function ns.CaptureMouseover()
    if not UnitExists("mouseover") then return nil, false end
    if C_Secrets and C_Secrets.ShouldUnitIdentityBeSecret and C_Secrets.ShouldUnitIdentityBeSecret("mouseover") then
        return nil, true
    end
    local name, surname
    if UnitIsPlayer("mouseover") then
        name, surname = UnitFullName("mouseover")
    else
        -- NPCs have no surname; UnitFullName may add a server component.
        name = UnitName("mouseover")
    end
    if issecretvalue and (issecretvalue(name) or issecretvalue(surname)) then return nil, true end
    if type(name) ~= "string" or name == "" then return nil, true end
    if surname ~= nil and type(surname) ~= "string" then return nil, true end
    if surname and surname ~= "" then
        if not NameUtil or not NameUtil.GetFullNameWithoutRealm then return nil, true end
        name = NameUtil.GetFullNameWithoutRealm(name, surname)
    end
    return name, false
end

-- Respect the client's chat restrictions before calling the emote API.
function ns.PerformEmote(token, targetName, targetUnavailable)
    token = ns.CanonicalToken(token)
    if not ns.Emotes[token] then
        Message(text.invalid)
        return
    end
    if targetUnavailable then
        Message(text.targetUnavailable)
        return
    end
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then
        Message(text.restricted)
        return
    end
    local perform = C_ChatInfo and C_ChatInfo.PerformEmote or DoEmote
    if not perform then
        Message(text.unavailable)
        return
    end
    -- Blizzard's chat handler treats true as restricted, false/nil as accepted.
    local restricted = perform(token, targetName)
    if restricted then
        Message(text.restricted)
    else
        ns.RecordUse(token)
    end
end

function Wheely:OnBinding(state)
    if not ns.ready then return end
    if state == "down" then
        if not wheel:IsShown() then wheel:Open(true) end
    elseif state == "up" and wheel.held then
        wheel:Confirm()
    end
end

function Wheely:Toggle()
    if not ns.ready then return end
    if wheel:IsShown() then wheel:Hide() else wheel:Open(false) end
end

local function SlashCommand(input)
    input = input:match("^%s*(.-)%s*$")
    local command = input:lower()
    if command == "" then
        Wheely:Toggle()
    elseif command == "help" then
        Message(text.help)
    elseif command == "list" then
        for _, token in ipairs(ns.EmoteOrder) do
            local emote = ns.Emotes[token]
            Message(token .. " — " .. emote.label .. (emote.animated and "" or text.textOnly))
        end
    elseif command == "reset" then
        wheel:Hide()
        WheelyDB.slots = ns.NormalizeSlots(nil)
        WheelyDB.usage = {}
        Message(text.saved)
    else
        local slot, token = command:match("^set%s+(%d+)%s+([a-z]+)$")
        slot = tonumber(slot)
        token = ns.CanonicalToken(token and token:upper())
        if not slot or slot < 1 or slot > #ns.Defaults or not ns.Emotes[token] then
            Message(text.invalid)
            return
        end
        wheel:Hide()
        WheelyDB.slots[slot] = token
        ns.InvalidateRanking()
        Message(text.saved)
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, _, name)
    if name ~= addonName then return end
    if type(WheelyDB) ~= "table" then WheelyDB = {} end
    WheelyDB.slots = ns.LoadSlots(WheelyDB.slots, WheelyDB.layoutVersion)
    WheelyDB.layoutVersion = 1
    WheelyDB.usage = ns.NormalizeUsage(WheelyDB.usage)
    ns.InvalidateRanking()
    ns.ready = true
    SLASH_WHEELY1 = "/wheely"
    SlashCmdList.WHEELY = SlashCommand
    self:UnregisterEvent("ADDON_LOADED")
    Message(text.ready)
end)
