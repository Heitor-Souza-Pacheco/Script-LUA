local EventManager = {}
EventManager.Connections = {}

function EventManager:Start(workspace, scanner, keywords, registry, esp, highlightConfig)
    self:Stop()
    table.insert(self.Connections, workspace.DescendantAdded:Connect(function(instance)
        if scanner:IsTarget(instance, keywords) then
            registry:Add(instance)
            esp:Add(instance, highlightConfig)
        end
    end))
    table.insert(self.Connections, workspace.DescendantRemoving:Connect(function(instance)
        registry:Remove(instance)
        esp:Remove(instance)
    end))
end

function EventManager:Stop()
    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end
    table.clear(self.Connections)
end

return EventManager
