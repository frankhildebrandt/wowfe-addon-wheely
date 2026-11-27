local ns = ...

local anchor, center = CreateFrame('Frame'), CreateFrame('Frame')
local nodes = {}
for index = 1, ns.SlotsPerPage do nodes[index] = ns.Theme.Node(anchor, index) end
local motion = ns.CreateMotion(anchor, center, nodes)
local conceal, reveal = anchor.animationGroups[1], center.animationGroups[1]

local function Each(kind, group, target)
    local matches = {}
    for _, animation in ipairs(group.animations) do
        if animation.kind == kind and animation.target == target then matches[#matches + 1] = animation end
    end
    return matches
end

local function Close(a, b) return math.abs(a - b) < 1e-9 end

assert(not anchor:IsShown(), 'The ring starts hidden')

-- Every icon flies out of the wheel center, overshoots, settles at full size and flashes once.
local previousDelay = 0
for index, node in ipairs(nodes) do
    local flight = assert(node.animationGroups[1], 'Each icon needs its own native flight')
    local x, y = ns.Geometry.Offset(index)
    local scales = Each('Scale', flight, node)
    assert(#scales >= 2)
    local netScale = 1
    for _, scale in ipairs(scales) do
        assert(scale.Origin[1] == 'CENTER' and Close(scale.Origin[2], -x) and Close(scale.Origin[3], -y),
            'Icons must scale around the wheel center, not their own center')
        -- Finished scale animations keep their end factor while later orders multiply onto it.
        netScale = netScale * scale.ScaleTo[1]
    end
    assert(scales[1].ScaleFrom[1] < 0.5 and scales[1].ScaleTo[1] > 1, 'Icons start small and overshoot')
    assert(Close(netScale, 1), 'Icons must land at their exact size')
    local alphas = Each('Alpha', flight, node)
    local hold = alphas[1]
    assert(hold.FromAlpha[1] == 0 and hold.ToAlpha[1] == 0 and hold.Order[1] == 1)
    assert(hold.Duration[1] > previousDelay, 'Icons must appear one after another, clockwise')
    previousDelay = hold.Duration[1]
    assert(alphas[#alphas].ToAlpha[1] == 1)
    local bling = Each('Alpha', flight, node.bling)
    assert(#bling == 2 and bling[1].ToAlpha[1] > 0 and bling[2].ToAlpha[1] == 0, 'Landing flashes once')
end
assert(previousDelay < 0.2, 'The last icon must start quickly enough for fast flicks')

motion:Open()
assert(anchor:IsShown() and anchor.alpha == 1 and reveal:IsPlaying())
for _, node in ipairs(nodes) do assert(node.animationGroups[1]:IsPlaying()) end

motion:Close()
assert(conceal:IsPlaying() and anchor:IsShown(), 'Closing fades the ring instead of cutting it')
assert(conceal.toFinalAlpha)
motion:Close(); assert(conceal.plays == 1, 'Closing twice must not restart the fade')
conceal:Complete(); assert(not anchor:IsShown())
motion:Close(); assert(conceal.plays == 1, 'A hidden ring has nothing to fade')

motion:Open(); motion:Close()
local flightPlays = nodes[1].animationGroups[1].plays
motion:Open()
assert(not conceal:IsPlaying() and anchor:IsShown(), 'Reopening during the fade must cancel it')
assert(nodes[1].animationGroups[1].plays == flightPlays + 1, 'Reopening restarts the icon flight')

motion:Finish()
assert(not anchor:IsShown() and not conceal:IsPlaying() and not reveal:IsPlaying())
for _, node in ipairs(nodes) do assert(not node.animationGroups[1]:IsPlaying()) end

for _, frame in ipairs({ anchor, center, unpack(nodes) }) do
    assert(not frame.scripts.OnUpdate, 'Animations must run natively, without Lua per frame')
end
print('PASS: native staggered flight, overshoot, landing flash, fade-out, reopening and cleanup')
