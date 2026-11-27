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

-- Every icon jumps to the wheel center while hidden, flies out, overshoots, settles and flashes.
local previousDelay = 0
for index, node in ipairs(nodes) do
    local flight = assert(node.animationGroups[1], 'Each icon needs its own native flight')
    local x, y = ns.Geometry.Offset(index)
    local moves = Each('Translation', flight, node)
    assert(#moves == 2, 'Icons move with plain translations')
    assert(Close(moves[1].Offset[1], -x) and Close(moves[1].Offset[2], -y) and moves[1].Order[1] == 1,
        'Icons start in the wheel center')
    assert(Close(moves[2].Offset[1], x) and Close(moves[2].Offset[2], y) and moves[2].Order[1] == 2,
        'Icons fly back out to their slot')
    assert(moves[2].Duration[1] >= 0.2, 'The flight must be slow enough to be seen')
    local netScale = 1
    -- Finished scale animations keep their end factor while later orders multiply onto it.
    for _, scale in ipairs(Each('Scale', flight, node)) do netScale = netScale * scale.ScaleTo[1] end
    assert(Close(netScale, 1), 'Icons must land at their exact size')
    local alphas = Each('Alpha', flight, node)
    local hold = alphas[1]
    assert(hold.FromAlpha[1] == 0 and hold.ToAlpha[1] == 0 and hold.Order[1] == 1, 'Icons stay hidden until their turn')
    assert(hold.Duration[1] > moves[1].Duration[1], 'The jump to the center happens while hidden')
    assert(hold.Duration[1] > previousDelay, 'Icons must appear one after another, clockwise')
    previousDelay = hold.Duration[1]
    assert(alphas[#alphas].ToAlpha[1] == 1)
    local bling = Each('Alpha', flight, node.bling)
    assert(#bling == 2 and bling[1].ToAlpha[1] > 0 and bling[2].ToAlpha[1] == 0, 'Landing flashes once')
end
assert(previousDelay <= 0.25, 'The last icon must start quickly enough for fast flicks')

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
