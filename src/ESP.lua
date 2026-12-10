local ESP = {}
ESP.Active = true
ESP.Highlights = {}

function ESP:Add(instance, config)
    if not self.Active or not instance or not instance.Parent then return end
    if self.Highlights[instance] then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "ZCode_MatchaHighlight"
    highlight.Adornee = instance
    highlight.FillColor = config.FillColor
    highlight.OutlineColor = config.OutlineColor
    highlight.FillTransparency = config.FillTransparency
    highlight.OutlineTransparency = config.OutlineTransparency
    highlight.DepthMode = Enum.HighlightDepthMode.Occluded
    highlight.Parent = game:GetService("CoreGui")
    self.Highlights[instance] = highlight
end

function ESP:Remove(instance)
    local highlight = self.Highlights[instance]
    if highlight then
        highlight:Destroy()
        self.Highlights[instance] = nil
    end
end

function ESP:SetEnabled(enabled)
    self.Active = enabled
    if not enabled then self:Clear() end
end

function ESP:Clear()
    for instance, highlight in pairs(self.Highlights) do
        if highlight then highlight:Destroy() end
        self.Highlights[instance] = nil
    end
end

return ESP
