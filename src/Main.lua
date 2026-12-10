-- Z-CODE | Entry point for an authorized experience.
-- Run this script only where the experience developers have permitted it.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local root = script and script.Parent
local function loadModule(name)
    if root then return require(root:WaitForChild(name)) end
    error("Execute src/Main.lua from the packaged project; modules must be available.")
end

local Config = loadModule("Config")
local Registry = loadModule("ObjectRegistry")
local Scanner = loadModule("ObjectScanner")
local ESP = loadModule("ESP")
local Events = loadModule("EventManager")
local Theme = loadModule("Theme")

local player = Players.LocalPlayer
if not player then return end

local existing = CoreGui:FindFirstChild("ZCode_Interface")
if existing then existing:Destroy() end
ESP:Clear()
Registry:Clear()

local gui = Instance.new("ScreenGui")
gui.Name = "ZCode_Interface"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(270, 154)
frame.Position = UDim2.new(0, 24, 0.35, 0)
frame.BackgroundColor3 = Theme.Background
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local stroke = Instance.new("UIStroke")
stroke.Color = Theme.Accent
stroke.Thickness = 1
stroke.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 34)
title.Position = UDim2.fromOffset(10, 6)
title.BackgroundTransparency = 1
title.Text = Config.Name .. "  /  " .. Config.Version
title.TextColor3 = Theme.Text
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 24)
status.Position = UDim2.fromOffset(10, 43)
status.BackgroundTransparency = 1
status.TextColor3 = Theme.Muted
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.Text = "Preparando varredura..."
status.Parent = frame

local function makeButton(text, x, width)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(width, 30)
    button.Position = UDim2.fromOffset(x, 82)
    button.BackgroundColor3 = Theme.Surface
    button.TextColor3 = Theme.Text
    button.Text = text
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 12
    button.AutoButtonColor = true
    button.Parent = frame
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
    return button
end

local scanButton = makeButton("Atualizar", 10, 112)
local espButton = makeButton("ESP: ON", 130, 130)
local closeButton = makeButton("Fechar", 10, 250)
closeButton.Position = UDim2.fromOffset(10, 119)

local function refresh()
    local found = Scanner:Scan(Workspace, Config.TargetKeywords, Registry, ESP, Config.Highlight)
    status.Text = ("Matchas identificados: %d"):format(Registry:Count())
end

scanButton.MouseButton1Click:Connect(refresh)
espButton.MouseButton1Click:Connect(function()
    ESP:SetEnabled(not ESP.Active)
    espButton.Text = ESP.Active and "ESP: ON" or "ESP: OFF"
    if ESP.Active then refresh() end
end)

closeButton.MouseButton1Click:Connect(function()
    Events:Stop()
    ESP:Clear()
    Registry:Clear()
    gui:Destroy()
end)

Events:Start(Workspace, Scanner, Config.TargetKeywords, Registry, ESP, Config.Highlight)
refresh()

local dragging, dragStart, startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)
title.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
title.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)
