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

local emote = ns.Emotes.WAVE
ns.Theme.Select(node, true)
ns.Theme.Paint(node, emote, 7)
assert(node.icon.texture == emote.icon and node.label.text == emote.label and node.number.text == 7)
assert(not node.glow.shown and not node.highlight.shown, 'Painting a page clears an old selection')
ns.Theme.Select(node, true)
assert(node.glow.shown and node.highlight.shown)
print('PASS: round icons, verified Forever textures, trimmed borders, shadows and selection')
