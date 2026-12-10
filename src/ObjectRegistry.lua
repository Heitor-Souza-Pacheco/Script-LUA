local Registry = {}
Registry.Items = {}

function Registry:Add(instance)
    if typeof(instance) ~= "Instance" then return end
    self.Items[instance] = true
end

function Registry:Remove(instance)
    self.Items[instance] = nil
end

function Registry:GetAll()
    local result = {}
    for instance in pairs(self.Items) do
        if instance and instance.Parent then
            table.insert(result, instance)
        else
            self.Items[instance] = nil
        end
    end
    return result
end

function Registry:Count()
    local count = 0
    for instance in pairs(self.Items) do
        if instance and instance.Parent then count += 1 end
    end
    return count
end

function Registry:Clear()
    table.clear(self.Items)
end

return Registry
