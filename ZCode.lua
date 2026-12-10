--[[
    Z-CODE v1.0.0
    Scanner de Matchas visíveis para experiência com autorização explícita.
    Bundle independente para ambiente Lua compatível com a API cliente do Roblox.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local Config = {
    Name = "Z-CODE",
    Version = "1.0.0",
    Keywords = { "matcha", "matcha espelhado", "matchaespelhado" },
    Highlight = {
        FillColor = Color3.fromRGB(40, 220, 150),
        OutlineColor = Color3.fromRGB(235, 255, 245),
        FillTransparency = 0.72,
        OutlineTransparency = 0,
    },
    Theme = {
        Background = Color3.fromRGB(16, 17, 22),
        Surface = Color3.fromRGB(25, 27, 34),
        Accent = Color3.fromRGB(190, 55, 65),
        Text = Color3.fromRGB(242, 242, 245),
        Muted = Color3.fromRGB(155, 158, 168),
    },
}

local player = Players.LocalPlayer
if not player then
    warn("[Z-CODE] LocalPlayer indisponível.")
    return
end

local oldGui = CoreGui:FindFirstChild("ZCode_Interface")
if oldGui then oldGui:Destroy() end

local registry = {}
local highlights = {}
local connections = {}
local espEnabled = true
local running = true

local function hasKeyword(name)
    local normalized = string.lower(name or "")
    for _, keyword in ipairs(Config.Keywords) do
        if string.find(normalized, string.lower(keyword), 1, true) then
            return true
        end
    end
    return false
end

local function isTarget(instance)
    if not instance or not (instance:IsA("Model") or instance:IsA("BasePart")) then
        return false
    end

    if hasKeyword(instance.Name) then
        return true
    end

    local parent = instance.Parent
    while parent and parent ~= Workspace do
        if parent:IsA("Model") and hasKeyword(parent.Name) then
            -- Destaca o Model, evitando um Highlight para cada peça filha.
            return false
        end
        parent = parent.Parent
    end

    if instance:IsA("BasePart") and instance.Parent and instance.Parent:IsA("Model") then
        return hasKeyword(instance.Parent.Name)
    end
    return false
end

local function addTarget(instance)
    if not running or not espEnabled or not instance or not instance.Parent then return end
    if registry[instance] then return end

    registry[instance] = true
    local highlight = Instance.new("Highlight")
    highlight.Name = "ZCode_MatchaHighlight"
    highlight.Adornee = instance
    highlight.FillColor = Config.Highlight.FillColor
    highlight.OutlineColor = Config.Highlight.OutlineColor
    highlight.FillTransparency = Config.Highlight.FillTransparency
    highlight.OutlineTransparency = Config.Highlight.OutlineTransparency
    highlight.DepthMode = Enum.HighlightDepthMode.Occluded
    highlight.Parent = CoreGui
    highlights[instance] = highlight
end

local function removeTarget(instance)
    registry[instance] = nil
    local highlight = highlights[instance]
    if highlight then
        highlight:Destroy()
        highlights[instance] = nil
    end
end

local function scan()
    local found = 0
    for _, instance in ipairs(Workspace:GetDescendants()) do
        if isTarget(instance) then
            addTarget(instance)
        end
    end
    for instance in pairs(registry) do
        if instance and instance.Parent then
            found += 1
        else
            removeTarget(instance)
        end
    end
    return found
end

local gui = Instance.new("ScreenGui")
gui.Name = "ZCode_Interface"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = CoreGui

local frame = Instance.new("Frame")
frame.Name = "MainPanel"
frame.Size = UDim2.fromOffset(270, 158)
frame.Position = UDim2.new(0, 24, 0.35, 0)
frame.BackgroundColor3 = Config.Theme.Background
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local outline = Instance.new("UIStroke")
outline.Color = Config.Theme.Accent
outline.Thickness = 1
outline.Parent = frame

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -20, 0, 34)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = Config.Name .. "  /  " .. Config.Version
title.TextColor3 = Config.Theme.Text
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 24)
status.Position = UDim2.fromOffset(10, 40)
status.BackgroundTransparency = 1
status.Text = "Iniciando scanner..."
status.TextColor3 = Config.Theme.Muted
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

local function makeButton(label, position, size)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = Config.Theme.Surface
    button.TextColor3 = Config.Theme.Text
    button.Text = label
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 12
    button.AutoButtonColor = true
    button.Parent = frame
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
    return button
end

local scanButton = makeButton("Atualizar", UDim2.fromOffset(10, 76), UDim2.fromOffset(112, 30))
local espButton = makeButton("ESP: ON", UDim2.fromOffset(130, 76), UDim2.fromOffset(130, 30))
local closeButton = makeButton("Fechar", UDim2.fromOffset(10, 116), UDim2.fromOffset(250, 30))

local function refresh()
    local count = scan()
    status.Text = ("Matchas identificados: %d"):format(count)
end

scanButton.MouseButton1Click:Connect(refresh)
espButton.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    espButton.Text = espEnabled and "ESP: ON" or "ESP: OFF"
    if espEnabled then
        refresh()
    else
        for instance, highlight in pairs(highlights) do
            if highlight then highlight:Destroy() end
            highlights[instance] = nil
        end
    end
end)

local function shutdown()
    if not running then return end
    running = false
    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end
    table.clear(connections)
    for instance, highlight in pairs(highlights) do
        if highlight then highlight:Destroy() end
        highlights[instance] = nil
    end
    table.clear(registry)
    gui:Destroy()
end

closeButton.MouseButton1Click:Connect(shutdown)

table.insert(connections, Workspace.DescendantAdded:Connect(function(instance)
    if isTarget(instance) then
        addTarget(instance)
        status.Text = ("Matchas identificados: %d"):format(scan())
    end
end))

table.insert(connections, Workspace.DescendantRemoving:Connect(function(instance)
    removeTarget(instance)
    status.Text = ("Matchas identificados: %d"):format(scan())
end))

-- Arrastar o painel pela barra de título.
local UserInputService = game:GetService("UserInputService")
local dragging = false
local dragInput, dragStart, startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

table.insert(connections, UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end))

refresh()
print("[Z-CODE] Inicializado. Alvos visíveis e acessíveis no Workspace serão destacados.")
