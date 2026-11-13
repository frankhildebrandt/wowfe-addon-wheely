local _, ns = ...
local text, geometry, theme = ns.Text, ns.Geometry, ns.Theme
local wheel = CreateFrame("Frame", "WheelyWheel", UIParent)
ns.Wheel = wheel
wheel:SetAllPoints(UIParent)
wheel:SetFrameStrata("FULLSCREEN_DIALOG")
wheel:EnableMouse(true)
wheel:EnableMouseWheel(true)
wheel:Hide()
table.insert(UISpecialFrames, "WheelyWheel")

local anchor = CreateFrame("Frame", nil, UIParent)
anchor:SetSize(1, 1)
anchor:SetFrameStrata("FULLSCREEN_DIALOG")
local center = theme.Panel(anchor, 136, 78, 0)
local title = theme.Label(center, "GameFontNormal", 0, 22, 116)
title:SetText(text.title)
local current = theme.Label(center, "GameFontHighlight", 0, 0, 116)
local hint = theme.Label(center, "GameFontHighlightSmall", 0, -22, 116)
hint:SetText(text.hint)
local help = theme.Panel(anchor, 326, 48, -185)
local action = theme.Label(help, "GameFontNormalSmall", 0, 9, 304)
local dismiss = theme.Label(help, "GameFontHighlightSmall", 0, -9, 304)
dismiss:SetText(text.dismiss)

local nodes = {}
for index = 1, ns.SlotsPerPage do
    nodes[index] = theme.Node(anchor, index)
end

local motion = ns.CreateMotion(anchor, function(expansion)
    for index, node in ipairs(nodes) do
        local x, y = geometry.Offset(index)
        node:ClearAllPoints()
        node:SetPoint("CENTER", anchor, "CENTER", x * expansion, y * expansion)
    end
end)

function wheel:SlotIndex(index)
    return ((self.page or 1) - 1) * ns.SlotsPerPage + index
end

function wheel:Refresh()
    for index, node in ipairs(nodes) do
        local slot = self:SlotIndex(index)
        local emote = ns.Emotes[WheelyDB.slots[slot]]
        node.icon:SetTexture(emote.icon)
        node.label:SetText(emote.label)
        node.number:SetText(slot)
        theme.Select(node, self.selected == index)
    end
    local selected = self.selected and ns.Emotes[WheelyDB.slots[self:SlotIndex(self.selected)]]
    current:SetText(selected and selected.label or text.cancel)
    local instruction = self.held and text.release or text.click
    action:SetText(instruction .. (selected and not selected.animated and text.textOnly or ""))
    hint:SetText(string.format(text.page, self.page, ns.PageCount))
end

function wheel:ChangePage(delta)
    if not self:IsShown() or delta == 0 then return end
    local direction = delta > 0 and -1 or 1
    self.page = (self.page - 1 + direction) % ns.PageCount + 1
    self:Refresh()
end

function wheel:UpdateSelection()
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    x, y = x / scale, y / scale
    if (x - self.openX) ^ 2 + (y - self.openY) ^ 2 >= 8 ^ 2 then self.armed = true end
    local selected = self.armed and geometry.Sector(x - self.centerX, y - self.centerY) or nil
    if self.selected ~= selected then
        self.selected = selected
        self:Refresh()
    end
end

function wheel:Open(held)
    WheelyDB.slots = ns.LearnSlots(WheelyDB.slots, WheelyDB.usage)
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    self.openX, self.openY, self.armed = x / scale, y / scale, false
    self.centerX, self.centerY = geometry.ClampCenter(x / scale, y / scale, UIParent:GetWidth(), UIParent:GetHeight())
    anchor:ClearAllPoints()
    anchor:SetPoint("CENTER", UIParent, "BOTTOMLEFT", self.centerX, self.centerY)
    self.held, self.selected, self.page = held, nil, 1
    self:Refresh()
    self:Show()
    motion:To(1)
end

function wheel:Confirm()
    if not self:IsShown() then return end
    self:UpdateSelection()
    local token = self.selected and WheelyDB.slots[self:SlotIndex(self.selected)]
    self:Hide()
    if token then ns.PerformEmote(token) end
end

wheel:SetScript("OnUpdate", function(self) self:UpdateSelection() end)
wheel:SetScript("OnMouseWheel", function(self, delta) self:ChangePage(delta) end)
wheel:SetScript("OnMouseUp", function(self, button)
    if button == "LeftButton" then
        self:Confirm()
    elseif button == "RightButton" then
        self:ChangePage(-1)
    end
end)
wheel:SetScript("OnHide", function(self)
    self.held, self.selected = nil, nil
    motion:To(0)
end)
wheel:RegisterEvent("PLAYER_ENTERING_WORLD")
wheel:RegisterEvent("DISPLAY_SIZE_CHANGED")
wheel:RegisterEvent("UI_SCALE_CHANGED")
wheel:SetScript("OnEvent", function(self)
    self:Hide()
    motion:Finish()
end)
