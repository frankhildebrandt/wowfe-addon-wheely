-- Minimal WoW widget doubles. They reject unknown methods and record what the tests inspect.
local ui = { frames = {}, calls = {} }

local function Count(method)
    ui.calls[method] = (ui.calls[method] or 0) + 1
end

-- Wrap an object so every unknown method call fails loudly.
local function Strict(object, kind)
    return setmetatable(object, { __index = function(_, method)
        error('Unexpected ' .. kind .. ' method: ' .. tostring(method), 2)
    end })
end

-- Animations only store their configuration: Set<Name>(...) becomes animation[Name] = { ... }.
local function Animation(kind, owner)
    local animation = { kind = kind, target = owner }
    function animation:SetTarget(target) self.target = target end
    for _, setter in ipairs({ 'FromAlpha', 'ToAlpha', 'ScaleFrom', 'ScaleTo', 'Origin', 'Offset',
        'Duration', 'Order', 'Smoothing' }) do
        animation['Set' .. setter] = function(self, ...) self[setter] = { ... } end
    end
    return Strict(animation, kind .. ' animation')
end

-- Animation groups model only the playback state; Complete() simulates the client finishing one.
local function AnimationGroup(owner)
    local group = { animations = {}, scripts = {}, state = 'stopped', plays = 0 }
    function group:CreateAnimation(kind)
        local animation = Animation(kind, owner)
        self.animations[#self.animations + 1] = animation
        return animation
    end
    function group:Restart() self.state, self.plays = 'playing', self.plays + 1 end
    function group:Play() self.state, self.plays = 'playing', self.plays + 1 end
    function group:Stop() self.state = 'stopped' end
    function group:IsPlaying() return self.state == 'playing' end
    function group:SetToFinalAlpha(value) self.toFinalAlpha = value end
    function group:SetScript(event, callback) self.scripts[event] = callback end
    function group:Complete()
        self.state = 'stopped'
        if self.scripts.OnFinished then self.scripts.OnFinished(self) end
    end
    return Strict(group, 'animation group')
end

-- Textures and font strings keep the state the theme tests assert on.
local function Region()
    local region = { shown = true, alpha = 1 }
    function region:SetTexture(path) Count('SetTexture'); self.texture = path end
    function region:SetText(value) Count('SetText'); self.text = value end
    function region:SetShown(shown) self.shown = shown end
    function region:SetAlpha(alpha) self.alpha = alpha end
    function region:AddMaskTexture(mask) self.mask = mask end
    function region:SetTexCoord(...) self.texCoord = { ... } end
    function region:SetTextColor(...) self.textColor = { ... } end
    function region:SetVertexColor(...) self.vertexColor = { ... } end
    function region:SetBlendMode(mode) self.blendMode = mode end
    function region:SetPoint(...) self.point = { ... } end
    function region:SetSize(width, height) self.width, self.height = width, height end
    for _, method in ipairs({ 'SetAllPoints', 'SetWidth', 'SetJustifyH', 'SetWordWrap',
        'SetShadowColor', 'SetShadowOffset' }) do
        region[method] = function() end
    end
    return Strict(region, 'region')
end

function CreateFrame(_, name)
    local frame = { scripts = {}, shown = true, alpha = 1, scale = 1, animationGroups = {} }
    function frame:SetScript(event, callback) self.scripts[event] = callback end
    function frame:Show() self.shown = true end
    function frame:IsShown() return self.shown end
    function frame:Hide()
        local wasShown = self.shown
        self.shown = false
        if wasShown and self.scripts.OnHide then self.scripts.OnHide(self) end
    end
    function frame:CreateTexture() return Region() end
    function frame:CreateFontString() return Region() end
    function frame:CreateMaskTexture() return Region() end
    function frame:CreateAnimationGroup()
        local group = AnimationGroup(self)
        self.animationGroups[#self.animationGroups + 1] = group
        return group
    end
    function frame:GetEffectiveScale() return 1 end
    function frame:GetWidth() return 1000 end
    function frame:GetHeight() return 800 end
    function frame:SetAlpha(alpha) self.alpha = alpha end
    for _, method in ipairs({ 'SetAllPoints', 'SetFrameStrata', 'EnableMouse', 'SetSize',
        'SetPoint', 'SetBackdrop', 'SetBackdropColor', 'SetBackdropBorderColor', 'EnableMouseWheel',
        'ClearAllPoints', 'RegisterEvent', 'UnregisterEvent' }) do
        frame[method] = function() end
    end
    ui.frames[#ui.frames + 1] = frame
    if name then _G[name] = frame end
    return frame
end

return ui
