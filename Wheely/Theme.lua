local _, ns = ...
local theme = {}
ns.Theme = theme

-- Every texture is referenced by Blizzard's own Forever UI (see tests/theme.lua).
-- Most files do not center their artwork: x/y is the measured center of the drawn
-- circle in file pixels (y downwards), radius its outer edge, inner the ring's hole.
local ART = {
    ring = { path = "Interface\\Minimap\\MiniMap-TrackingBorder", size = 64, x = 19.8, y = 18.9, radius = 15.8, inner = 12.5 },
    glow = { path = "Interface\\TutorialFrame\\minimap-glow", size = 256, x = 93.6, y = 93.6, radius = 72.3 },
    highlight = { path = "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", size = 32, x = 16, y = 15.1, radius = 11.9 },
    bling = { path = "Interface\\Cooldown\\star4", size = 128, x = 62.9, y = 60.1, radius = 36.8 },
}
local MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
theme.Art = ART
local GOLD, GREY, WHITE = { 1, 0.82, 0 }, { 0.6, 0.6, 0.6 }, { 1, 1, 1 }

-- Outer radius of the brass ring on screen; everything else is derived from it.
local RADIUS = 26
local RING_SCALE = RADIUS / ART.ring.radius
local ICON = 2 * (ART.ring.inner * RING_SCALE + 1)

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

-- Scale and offset a texture so its drawn circle is centered on the node with the given radius.
local function Fit(node, layer, subLevel, art, radius)
    local texture = node:CreateTexture(nil, layer, nil, subLevel)
    local scale = radius / art.radius
    texture:SetSize(art.size * scale, art.size * scale)
    texture:SetPoint("CENTER", node, "CENTER", (art.size / 2 - art.x) * scale, (art.y - art.size / 2) * scale)
    texture:SetTexture(art.path)
    return texture
end

-- Same as Fit, blended additively like Blizzard's highlights and flashes.
local function Glow(node, layer, subLevel, art, radius)
    local texture = Fit(node, layer, subLevel, art, radius)
    texture:SetBlendMode("ADD")
    return texture
end

-- Round, trimmed icon filling the ring's hole; the mask survives later SetTexture calls.
local function RoundIcon(node)
    local icon = node:CreateTexture(nil, "ARTWORK", nil, 0)
    icon:SetSize(ICON, ICON)
    icon:SetPoint("CENTER", node, "CENTER", 0, 0)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local mask = node:CreateMaskTexture()
    mask:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(icon)
    icon:AddMaskTexture(mask)
    return icon
end

-- Soft dark disc below the ring so icons stay readable over bright scenery.
local function Shadow(node)
    local shadow = node:CreateTexture(nil, "BACKGROUND", nil, 0)
    shadow:SetSize(2 * RADIUS + 6, 2 * RADIUS + 6)
    shadow:SetPoint("CENTER", node, "CENTER", 2, -3)
    shadow:SetTexture(MASK)
    shadow:SetVertexColor(0, 0, 0, 0.6)
    return shadow
end

-- A round minimap-style emote button without any secure button behavior.
function theme.Node(parent, index)
    local node = CreateFrame("Frame", nil, parent)
    node:SetSize(2 * RADIUS, 2 * RADIUS)
    node:SetPoint("CENTER", parent, "CENTER", ns.Geometry.Offset(index))
    node.shadow = Shadow(node)
    node.icon = RoundIcon(node)
    node.highlight = Glow(node, "ARTWORK", 1, ART.highlight, ICON / 2)
    node.ring = Fit(node, "OVERLAY", 0, ART.ring, RADIUS)
    node.glow = Glow(node, "OVERLAY", 1, ART.glow, RADIUS + 2)
    node.glow:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
    node.bling = Glow(node, "OVERLAY", 2, ART.bling, RADIUS * 1.5)
    node.bling:SetAlpha(0)
    node.label = theme.Label(node, "GameFontNormalSmall", 0, -(RADIUS + 9), 104)
    node.number = theme.Label(node, "NumberFontNormalSmallGray", RADIUS - 2, RADIUS - 2, 24)
    node.number:SetJustifyH("RIGHT")
    return node
end

-- Show an emote on a node and clear any highlight left from an earlier page or opening.
function theme.Paint(node, emote, slot)
    node.icon:SetTexture(emote.icon)
    node.label:SetText(emote.label)
    node.number:SetText(slot)
    theme.Select(node, false)
end

function theme.Select(node, selected)
    node.highlight:SetShown(selected)
    node.glow:SetShown(selected)
    local label, number = selected and WHITE or GOLD, selected and GOLD or GREY
    node.label:SetTextColor(label[1], label[2], label[3])
    node.number:SetTextColor(number[1], number[2], number[3])
end
