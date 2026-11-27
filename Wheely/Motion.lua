local _, ns = ...

-- Seconds. All motion runs in the client's native animation system, never in Lua OnUpdate.
local STAGGER, FLIGHT, FADE_IN, SETTLE, FLASH = 0.03, 0.24, 0.12, 0.1, 0.35
local REVEAL, CONCEAL = 0.18, 0.12
local START_SCALE, OVERSHOOT = 0.5, 1.12

local function Alpha(group, target, from, to, duration, order)
    local animation = group:CreateAnimation("Alpha")
    animation:SetTarget(target)
    animation:SetFromAlpha(from)
    animation:SetToAlpha(to)
    animation:SetDuration(duration)
    animation:SetOrder(order)
    return animation
end

-- Scale around the target's own center.
local function Scale(group, target, from, to, duration, order, smoothing)
    local animation = group:CreateAnimation("Scale")
    animation:SetTarget(target)
    animation:SetScaleFrom(from, from)
    animation:SetScaleTo(to, to)
    animation:SetOrigin("CENTER", 0, 0)
    animation:SetDuration(duration)
    animation:SetOrder(order)
    animation:SetSmoothing(smoothing or "OUT")
    return animation
end

-- Duration 0 jumps instantly, as Blizzard's own loot and selector animations do.
local function Move(group, target, x, y, duration, order)
    local animation = group:CreateAnimation("Translation")
    animation:SetTarget(target)
    animation:SetOffset(x, y)
    animation:SetDuration(duration)
    animation:SetOrder(order)
    animation:SetSmoothing("OUT")
    return animation
end

-- Jump to the wheel center while hidden, wait for the icon's turn,
-- fly out to the slot while growing, overshoot, settle and flash.
local function Flight(node, index)
    local x, y = ns.Geometry.Offset(index)
    local group = node:CreateAnimationGroup()
    Move(group, node, -x, -y, 0, 1)
    Alpha(group, node, 0, 0, index * STAGGER, 1)
    Move(group, node, x, y, FLIGHT, 2)
    Alpha(group, node, 0, 1, FADE_IN, 2)
    Scale(group, node, START_SCALE, OVERSHOOT, FLIGHT, 2)
    Scale(group, node, 1, 1 / OVERSHOOT, SETTLE, 3, "IN_OUT")
    Alpha(group, node.bling, 0, 0.9, SETTLE, 3)
    Alpha(group, node.bling, 0.9, 0, FLASH, 4)
    return group
end

local function Reveal(center)
    local group = center:CreateAnimationGroup()
    Alpha(group, center, 0, 1, REVEAL, 1)
    Scale(group, center, 0.6, 1, REVEAL, 1)
    return group
end

-- Fade and shrink the whole ring, whatever is still in flight, then hide it.
local function Conceal(anchor)
    local group = anchor:CreateAnimationGroup()
    group:SetToFinalAlpha(true)
    Alpha(group, anchor, 1, 0, CONCEAL, 1)
    Scale(group, anchor, 1, 0.85, CONCEAL, 1, "IN")
    group:SetScript("OnFinished", function() anchor:Hide() end)
    return group
end

-- Visuals animate independently of input, so closing releases the mouse immediately.
function ns.CreateMotion(anchor, center, nodes)
    local conceal = Conceal(anchor)
    local intro = { Reveal(center) }
    for index, node in ipairs(nodes) do intro[#intro + 1] = Flight(node, index) end
    local motion = {}

    function motion:Open()
        conceal:Stop()
        anchor:SetAlpha(1)
        anchor:Show()
        for _, group in ipairs(intro) do group:Restart() end
    end

    function motion:Close()
        if anchor:IsShown() and not conceal:IsPlaying() then conceal:Play() end
    end

    function motion:Finish()
        conceal:Stop()
        for _, group in ipairs(intro) do group:Stop() end
        anchor:Hide()
    end

    anchor:Hide()
    return motion
end
