local Config = {}

Config.Name = "Z-CODE"
Config.Version = "1.0.0"
Config.ScanInterval = 2
Config.MaxDistance = 1500
Config.TargetKeywords = {
    "matcha",
    "matcha espelhado",
    "matchaespelhado",
}
Config.Highlight = {
    FillColor = Color3.fromRGB(40, 220, 150),
    OutlineColor = Color3.fromRGB(235, 255, 245),
    FillTransparency = 0.72,
    OutlineTransparency = 0,
}
Config.UI = {
    Background = Color3.fromRGB(16, 17, 22),
    Surface = Color3.fromRGB(25, 27, 34),
    Accent = Color3.fromRGB(190, 55, 65),
    Text = Color3.fromRGB(242, 242, 245),
    Muted = Color3.fromRGB(155, 158, 168),
}
return Config
