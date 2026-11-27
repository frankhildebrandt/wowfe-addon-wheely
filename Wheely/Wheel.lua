local _, ns = ...
local text, geometry, theme = ns.Text, ns.Geometry, ns.Theme
local GetCursorPosition, format = GetCursorPosition, string.format
local ARM_DISTANCE_SQUARED = 8 * 8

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
local page = theme.Label(center, "GameFontHighlightSmall", 0, -22, 116)

local nodes = {}
for index = 1, ns.SlotsPerPage do
    nodes[index] = theme.Node(anchor, index)
end
local motion = ns.CreateMotion(anchor, center, nodes)

function wheel:SlotIndex(index)
    return ((self.page or 1) - 1) * ns.SlotsPerPage + index
end

function wheel:EmoteAt(index)
    return ns.Emotes[WheelyDB.slots[self:SlotIndex(index)]]
end

-- Paint all icons of the current page; selection changes never repaint.
function wheel:ShowPage()
    for index, node in ipairs(nodes) do
        theme.Paint(node, self:EmoteAt(index), self:SlotIndex(index))
    end
    page:SetText(format(text.page, self.page, ns.PageCount))
    local selected = self.selected
    self.selected = nil
    self:Select(selected)
end

-- Move the highlight, touching only the previous and the new node.
function wheel:Select(index)
    if self.selected == index then return end
    if self.selected then theme.Select(nodes[self.selected], false) end
    self.selected = index
    if index then theme.Select(nodes[index], true) end
    current:SetText(index and self:EmoteAt(index).label or "")
end

function wheel:ChangePage(delta)
    if not self:IsShown() or delta == 0 then return end
    local direction = delta > 0 and -1 or 1
    self.page = (self.page - 1 + direction) % ns.PageCount + 1
    self:ShowPage()
end

-- Runs every frame while open, so it bails out as long as the cursor rests.
function wheel:UpdateSelection()
    local rawX, rawY = GetCursorPosition()
    if rawX == self.cursorX and rawY == self.cursorY then return end
    self.cursorX, self.cursorY = rawX, rawY
    local x, y = rawX / self.scale, rawY / self.scale
    if not self.armed then
        local dx, dy = x - self.openX, y - self.openY
        self.armed = dx * dx + dy * dy >= ARM_DISTANCE_SQUARED
    end
    if self.armed then self:Select(geometry.Sector(x - self.centerX, y - self.centerY)) end
end

function wheel:Open(held)
    self.targetName, self.targetUnavailable = ns.CaptureMouseover()
    ns.RefreshRanking()
    local rawX, rawY = GetCursorPosition()
    self.scale = UIParent:GetEffectiveScale()
    self.cursorX, self.cursorY = rawX, rawY
    self.openX, self.openY, self.armed = rawX / self.scale, rawY / self.scale, false
    self.centerX, self.centerY = geometry.ClampCenter(self.openX, self.openY, UIParent:GetWidth(), UIParent:GetHeight())
    anchor:ClearAllPoints()
    anchor:SetPoint("CENTER", UIParent, "BOTTOMLEFT", self.centerX, self.centerY)
    self.held, self.selected, self.page = held, nil, 1
    self:ShowPage()
    self:Show()
    motion:Open()
end

function wheel:Confirm()
    if not self:IsShown() then return end
    self:UpdateSelection()
    local token = self.selected and WheelyDB.slots[self:SlotIndex(self.selected)]
    local targetName, targetUnavailable = self.targetName, self.targetUnavailable
    self:Hide()
    if token then ns.PerformEmote(token, targetName, targetUnavailable) end
end

wheel:SetScript("OnUpdate", wheel.UpdateSelection)
wheel:SetScript("OnMouseWheel", wheel.ChangePage)
wheel:SetScript("OnMouseUp", function(self, button)
    if button == "LeftButton" then
        self:Confirm()
    elseif button == "RightButton" then
        self:ChangePage(-1)
    end
end)
-- Keep the chosen highlight visible while the ring fades; Open repaints anyway.
wheel:SetScript("OnHide", function(self)
    self.held, self.selected = nil, nil
    self.targetName, self.targetUnavailable = nil, nil
    motion:Close()
end)
wheel:RegisterEvent("PLAYER_ENTERING_WORLD")
wheel:RegisterEvent("DISPLAY_SIZE_CHANGED")
wheel:RegisterEvent("UI_SCALE_CHANGED")
wheel:SetScript("OnEvent", function(self)
    self:Hide()
    motion:Finish()
end)
