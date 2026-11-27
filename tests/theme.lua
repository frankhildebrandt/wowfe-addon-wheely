local ns = ...

-- Every path is referenced by Blizzard's own UI in Forever 1.60.1.70938
-- (commit bebcb6bf309cf41b41bd74f8ca651e6a105b2676), so the client ships it.
local verified = {
    ['Interface\\Minimap\\MiniMap-TrackingBorder'] = 'Blizzard_HelpPlate.xml, GroupLootFrame.xml',
    ['Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight'] = 'Blizzard_Minimap/Mainline/Minimap.xml',
    ['Interface\\TutorialFrame\\minimap-glow'] = 'Blizzard_HelpPlate.xml',
    ['Interface\\Cooldown\\star4'] = 'Blizzard_FrameXMLUtil/Mainline/Cooldown.xml',
    ['Interface\\CharacterFrame\\TempPortraitAlphaMask'] = 'Blizzard_BonusObjectiveTracker.lua',
}

local node = ns.Theme.Node(CreateFrame('Frame'), 1)
for _, key in ipairs({ 'shadow', 'ring', 'highlight', 'glow', 'bling' }) do
    local path = node[key].texture
    assert(verified[path], 'Unverified texture for ' .. key .. ': ' .. tostring(path))
end
assert(verified[node.shadow.texture] and node.shadow.vertexColor[1] == 0, 'The shadow is a dark disc')
assert(node.icon.mask and verified[node.icon.mask.texture], 'Icons must be masked round')
local left, right, top, bottom = unpack(node.icon.texCoord)
assert(left > 0 and right < 1 and top > 0 and bottom < 1, 'The baked-in square icon border must be trimmed')
assert(node.bling.alpha == 0, 'The landing flash is invisible at rest')
for _, key in ipairs({ 'highlight', 'glow', 'bling' }) do
    assert(node[key].blendMode == 'ADD', key .. ' must glow additively like Blizzard highlights')
end

-- The artwork inside each file must sit on the node center, not the file's own center:
-- minimap-glow, for example, draws its circle in the upper left of a 256 px canvas.
local function ArtCenter(texture, art)
    local scale = texture.width / art.size
    local x = texture.point[4] + (art.x - art.size / 2) * scale
    local y = texture.point[5] - (art.y - art.size / 2) * scale
    return x, y, art.radius * scale
end
local art = ns.Theme.Art
local ringX, ringY, ringRadius = ArtCenter(node.ring, art.ring)
assert(math.abs(ringX) < 1e-6 and math.abs(ringY) < 1e-6, 'The brass ring must be centered on the node')
local glowX, glowY, glowRadius = ArtCenter(node.glow, art.glow)
assert(math.abs(glowX) < 1e-6 and math.abs(glowY) < 1e-6, 'The selection glow must be centered on the ring')
assert(glowRadius > ringRadius and glowRadius < ringRadius * 1.2, 'The glow hugs the outside of the ring')
for _, key in ipairs({ 'highlight', 'bling' }) do
    local x, y = ArtCenter(node[key], art[key])
    assert(math.abs(x) < 1e-6 and math.abs(y) < 1e-6, key .. ' must be centered on the ring')
end
assert(node.icon.point[4] == 0 and node.icon.point[5] == 0)
local innerRadius = art.ring.inner * node.ring.width / art.ring.size
assert(node.icon.width / 2 > innerRadius and node.icon.width / 2 < ringRadius, 'The icon fills the hole, under the ring')

local emote = ns.Emotes.WAVE
ns.Theme.Select(node, true)
ns.Theme.Paint(node, emote, 7)
assert(node.icon.texture == emote.icon and node.label.text == emote.label and node.number.text == 7)
assert(not node.glow.shown and not node.highlight.shown, 'Painting a page clears an old selection')
ns.Theme.Select(node, true)
assert(node.glow.shown and node.highlight.shown)
print('PASS: round icons, verified Forever textures, trimmed borders, shadows and selection')
