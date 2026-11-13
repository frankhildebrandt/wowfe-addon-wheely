local _, ns = ...

ns.Geometry = { radius = 116, deadZone = 40, outerRadius = 192, margin = 184 }
local geometry = ns.Geometry
local step = 2 * math.pi / 8

-- Number sectors clockwise, starting at twelve o'clock.
function geometry.Sector(dx, dy)
    local distanceSquared = dx * dx + dy * dy
    if distanceSquared <= geometry.deadZone ^ 2 or distanceSquared > geometry.outerRadius ^ 2 then
        return nil
    end
    local angle = (math.pi / 2 - math.atan2(dy, dx)) % (2 * math.pi)
    return math.floor((angle + step / 2) / step) % 8 + 1
end

function geometry.Offset(index)
    local angle = math.pi / 2 - (index - 1) * step
    return math.cos(angle) * geometry.radius, math.sin(angle) * geometry.radius
end

-- Keep the complete wheel visible, including on small UI canvases.
function geometry.ClampCenter(x, y, width, height)
    local marginX = math.min(geometry.margin, width / 2)
    local marginY = math.min(geometry.margin, height / 2)
    return math.max(marginX, math.min(width - marginX, x)),
        math.max(marginY, math.min(height - marginY, y))
end
