local Scanner = {}

local function matches(instance, keywords)
    local name = string.lower(instance.Name or "")
    for _, keyword in ipairs(keywords) do
        if string.find(name, string.lower(keyword), 1, true) then
            return true
        end
    end
    return false
end

function Scanner:IsTarget(instance, keywords)
    if not instance or not (instance:IsA("Model") or instance:IsA("BasePart")) then
        return false
    end
    if matches(instance, keywords) then return true end
    if instance.Parent and matches(instance.Parent, keywords) then return true end
    return false
end

function Scanner:Scan(workspace, keywords, registry, esp, highlightConfig)
    local found = 0
    for _, instance in ipairs(workspace:GetDescendants()) do
        if self:IsTarget(instance, keywords) then
            registry:Add(instance)
            esp:Add(instance, highlightConfig)
            found += 1
        end
    end
    return found
end

return Scanner
