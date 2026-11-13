local _, ns = ...
local theme = {}
ns.Theme = theme

function theme.Label(parent, font, x, y, width)
    local label = parent:CreateFontString(nil, "OVERLAY", font)
    label:SetPoint("CENTER", parent, "CENTER", x, y)
    label:SetWidth(width)
    label:SetJustifyH("CENTER")
    label:SetWordWrap(false)
    label:SetShadowColor(0, 0, 0, 1)
    label:SetShadowOffset(1, -1)
    return label
end

function theme.Panel(parent, width, height, y)
    local panel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    panel:SetSize(width, height)
    panel:SetPoint("CENTER", parent, "CENTER", 0, y)
    panel:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    panel:SetBackdropColor(0.09, 0.09, 0.14, 0.96)
    panel:SetBackdropBorderColor(0.65, 0.65, 0.65, 1)
    return panel
end

local function ButtonTexture(node, layer, path, size)
    local texture = node:CreateTexture(nil, layer)
    texture:SetPoint("CENTER", node, "CENTER", 0, 0)
    texture:SetSize(size, size)
    texture:SetTexture(path)
    return texture
end

-- Use the original action-button art without action-button scripts or bindings.
function theme.Node(parent, index)
    local node = CreateFrame("Frame", nil, parent)
    node:SetSize(40, 40)
    node:SetPoint("CENTER", parent, "CENTER", ns.Geometry.Offset(index))
    node.icon = ButtonTexture(node, "ARTWORK", nil, 40)
    node.border = ButtonTexture(node, "OVERLAY", "Interface\\Buttons\\UI-Quickslot2", 73)
    node.highlight = ButtonTexture(node, "OVERLAY", "Interface\\Buttons\\ButtonHilight-Square", 40)
    node.highlight:SetBlendMode("ADD")
    node.highlight:SetAlpha(0.35)
    node.glow = ButtonTexture(node, "OVERLAY", "Interface\\Buttons\\UI-ActionButton-Border", 69)
    node.glow:SetBlendMode("ADD")
    node.glow:SetVertexColor(1, 0.82, 0, 0.85)
    node.label = theme.Label(node, "GameFontNormalSmall", 0, -36, 104)
    node.number = theme.Label(node, "NumberFontNormalSmallGray", 15, 14, 24)
    node.number:SetJustifyH("RIGHT")
    return node
end

function theme.Select(node, selected)
    node.highlight:SetShown(selected)
    node.glow:SetShown(selected)
    if selected then
        node.label:SetTextColor(1, 1, 1)
        node.number:SetTextColor(1, 0.82, 0)
    else
        node.label:SetTextColor(1, 0.82, 0)
        node.number:SetTextColor(0.6, 0.6, 0.6)
    end
end
