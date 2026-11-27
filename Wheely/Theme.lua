local _, ns = ...
local theme = {}
ns.Theme = theme

-- Every texture is referenced by Blizzard's own Forever UI (see tests/theme.lua).
local ART = {
    ring = "Interface\\Minimap\\MiniMap-TrackingBorder",
    mask = "Interface\\CharacterFrame\\TempPortraitAlphaMask",
    highlight = "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight",
    glow = "Interface\\TutorialFrame\\minimap-glow",
    bling = "Interface\\Cooldown\\star4",
}
local GOLD, GREY, WHITE = { 1, 0.82, 0 }, { 0.6, 0.6, 0.6 }, { 1, 1, 1 }

-- Classic minimap-button proportions (31 px button, 53 px ring at TOPLEFT,
-- 20 px hole at 7/-5), scaled up so emote icons stay readable.
local SCALE = 1.8
local SIZE = 31 * SCALE
local RING = 53 * SCALE
local HOLE = 20 * SCALE
local HOLE_X, HOLE_Y = 1.5 * SCALE, 0.5 * SCALE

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

-- Center a square texture on the ring's hole, where the icon sits.
local function HoleTexture(node, layer, subLevel, path, size)
    local texture = node:CreateTexture(nil, layer, nil, subLevel)
    texture:SetPoint("CENTER", node, "CENTER", HOLE_X, HOLE_Y)
    texture:SetSize(size, size)
    texture:SetTexture(path)
    return texture
end

-- Same as HoleTexture, blended additively like Blizzard's highlights and flashes.
local function GlowTexture(node, subLevel, path, size, layer)
    local texture = HoleTexture(node, layer or "OVERLAY", subLevel, path, size)
    texture:SetBlendMode("ADD")
    return texture
end

-- Round, trimmed icon; the mask survives later SetTexture calls on page changes.
local function RoundIcon(node)
    local icon = HoleTexture(node, "ARTWORK", 0, nil, HOLE)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local mask = node:CreateMaskTexture()
    mask:SetTexture(ART.mask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(icon)
    icon:AddMaskTexture(mask)
    return icon
end

-- Soft dark disc below the ring so icons stay readable over bright scenery.
local function Shadow(node)
    local shadow = HoleTexture(node, "BACKGROUND", 0, ART.mask, SIZE + 6)
    shadow:SetPoint("CENTER", node, "CENTER", HOLE_X + 2, HOLE_Y - 3)
    shadow:SetVertexColor(0, 0, 0, 0.6)
    return shadow
end

local function Ring(node)
    local ring = node:CreateTexture(nil, "OVERLAY", nil, 0)
    ring:SetPoint("TOPLEFT", node, "TOPLEFT", 0, 0)
    ring:SetSize(RING, RING)
    ring:SetTexture(ART.ring)
    return ring
end

-- A round minimap-style emote button without any secure button behavior.
function theme.Node(parent, index)
    local node = CreateFrame("Frame", nil, parent)
    node:SetSize(SIZE, SIZE)
    node:SetPoint("CENTER", parent, "CENTER", ns.Geometry.Offset(index))
    node.shadow = Shadow(node)
    node.icon = RoundIcon(node)
    node.highlight = GlowTexture(node, 1, ART.highlight, HOLE * 1.2, "ARTWORK")
    node.ring = Ring(node)
    node.glow = GlowTexture(node, 1, ART.glow, SIZE * 1.4)
    node.glow:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
    node.bling = GlowTexture(node, 2, ART.bling, SIZE * 1.5)
    node.bling:SetAlpha(0)
    node.label = theme.Label(node, "GameFontNormalSmall", 0, -(SIZE / 2 + 9), 104)
    node.number = theme.Label(node, "NumberFontNormalSmallGray", SIZE / 2 - 2, SIZE / 2 - 2, 24)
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
