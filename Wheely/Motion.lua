local _, ns = ...

-- Animate visuals independently so closing releases input immediately.
function ns.CreateMotion(frame, apply)
    local motion = { value = 0, target = 0 }

    function motion:Update(elapsed)
        local duration = self.target == 1 and 0.16 or 0.12
        self.elapsed = math.min(duration, self.elapsed + elapsed)
        local progress = self.elapsed / duration
        local eased = 1 - (1 - progress) ^ 3
        self.value = self.start + (self.target - self.start) * eased
        frame:SetAlpha(self.value)
        apply(0.78 + self.value * 0.22)
        if progress == 1 then
            frame:SetScript("OnUpdate", nil)
            if self.target == 0 then frame:Hide() end
        end
    end

    function motion:To(target)
        self.start, self.target, self.elapsed = self.value, target, 0
        frame:Show()
        frame:SetScript("OnUpdate", function(_, elapsed) self:Update(elapsed) end)
        self:Update(0)
    end

    function motion:Finish()
        self.value, self.target = 0, 0
        frame:SetScript("OnUpdate", nil)
        frame:SetAlpha(0)
        frame:Hide()
    end

    motion:Finish()
    return motion
end
