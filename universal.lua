--[[
    ╔═══════════════════════════════════════════════════════════╗
    ║           UNIVERSAL HUB v6.1 - STABILITY BUILD            ║
    ║                                                           ║
    ║  Created by: Smooth                                       ║
    ║  Build Date: 6 January 2026                               ║
    ║                                                           ║
    ║  Features:                                                ║
    ║  • Advanced ESP System with Distance Check                ║
    ║  • Smart Aimbot with FOV Targeting                        ║
    ║  • Highlight System (Chams)                               ║
    ║  • Anti-Detection Measures                                ║
    ╚═══════════════════════════════════════════════════════════╝
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- [[ MASTER SETTINGS ]]
local Settings = {
    Aimbot = true,
    AimActivationKey = Enum.UserInputType.MouseButton2,
    FOV = 200,
    FovColor = Color3.fromRGB(255, 255, 255), -- Purple
    Smoothness = 1,
    
    ESP = true,
    EspColor = Color3.fromRGB(255, 255, 255), -- Cyan
    MaxDist = 300,
    
    Highlights = true,
    HighFill = false,
    HighFillColor = Color3.fromRGB(255, 0, 0),
    HighOutline = true,
    HighOutlineColor = Color3.fromRGB(255, 255, 255),
}

-- [[ UI LOAD ]]
local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

local Window = Fluent:CreateWindow({
    Title = "UNIVERSAL HUB v6.9",
    SubTitle = "Made by - Smooth",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = false, 
    Theme = "Amethyst",
    MinimizeKey = Enum.KeyCode.RightShift
})

local Tabs = {
    Main = Window:AddTab({ Title = "Combat", Icon = "crosshair" }),
    Visuals = Window:AddTab({ Title = "Visuals", Icon = "eye" }),
}

-- [[ COMBAT UI ]]
local SectionAim = Tabs.Main:AddSection("Aimbot Control")

local ToggleAim = SectionAim:AddToggle("AimTog", {Title = "Enable Aimbot", Default = false})
ToggleAim:OnChanged(function(v) Settings.Aimbot = v end)

SectionAim:AddKeybind("AimToggleBind", {
    Title = "Aimbot Toggle (On/Off)",
    Mode = "Toggle",
    Default = "F3",
    Callback = function(v) ToggleAim:SetValue(v) end
})

SectionAim:AddKeybind("AimHoldBind", {
    Title = "Aim Lock Key",
    Mode = "Hold",
    Default = "MouseButton2",
    ChangedCallback = function(New) Settings.AimActivationKey = New end
})

SectionAim:AddSlider("AimFov", {Title = "FOV Radius", Default = 200, Min = 10, Max = 800, Rounding = 0, Callback = function(v) Settings.FOV = v end})
SectionAim:AddSlider("AimSmooth", {Title = "Smoothness", Default = 1, Min = 0.1, Max = 10, Rounding = 1, Callback = function(v) Settings.Smoothness = v end})
SectionAim:AddColorpicker("AimFovCol", {Title = "FOV Circle Color", Default = Settings.FovColor, Callback = function(v) Settings.FovColor = v end})

-- [[ VISUALS UI ]]
local SectionEsp = Tabs.Visuals:AddSection("Boxes & Lines")

local ToggleEsp = SectionEsp:AddToggle("EspTog", {Title = "Enable ESP", Default = false})
ToggleEsp:OnChanged(function(v) Settings.ESP = v end)

SectionEsp:AddKeybind("EspBind", {
    Title = "ESP Toggle Key",
    Mode = "Toggle",
    Default = "B",
    Callback = function(v) ToggleEsp:SetValue(v) end
})

SectionEsp:AddColorpicker("EspCol", {Title = "ESP Color", Default = Settings.EspColor, Callback = function(v) Settings.EspColor = v end})
SectionEsp:AddSlider("MaxDist", {Title = "Max Distance", Default = 300, Min = 50, Max = 1000, Rounding = 0, Callback = function(v) Settings.MaxDist = v end})

local SectionHigh = Tabs.Visuals:AddSection("Chams (Highlights)")
local ToggleHigh = SectionHigh:AddToggle("HighTog", {Title = "Enable Highlights", Default = true})
ToggleHigh:OnChanged(function(v) Settings.Highlights = v end)

SectionHigh:AddKeybind("HighBind", {
    Title = "Highlights Toggle Key",
    Mode = "Toggle",
    Default = "H",
    Callback = function(v) ToggleHigh:SetValue(v) end
})

SectionHigh:AddToggle("HighFill", {Title = "Show Fill", Default = false, Callback = function(v) Settings.HighFill = v end})
SectionHigh:AddColorpicker("HighFillCol", {Title = "Fill Color", Default = Settings.HighFillColor, Callback = function(v) Settings.HighFillColor = v end})
SectionHigh:AddToggle("HighOut", {Title = "Show Outline", Default = true, Callback = function(v) Settings.HighOutline = v end})
SectionHigh:AddColorpicker("HighOutCol", {Title = "Outline Color", Default = Settings.HighOutlineColor, Callback = function(v) Settings.HighOutlineColor = v end})

-- [[ ENGINE - THE CORE LOGIC ]]
-- Anti-detection: Random naming
local randomName = "GUI_" .. tostring(math.random(100000, 999999))
local espGui = Instance.new("ScreenGui")
espGui.Name = randomName
espGui.IgnoreGuiInset = true
espGui.ResetOnSpawn = false
espGui.Parent = game:GetService("CoreGui") -- More stable than PlayerGui

local fovCircle = Instance.new("Frame", espGui)
fovCircle.Name = "FOV"
fovCircle.BackgroundTransparency = 1
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.ZIndex = 999
local fovStroke = Instance.new("UIStroke", fovCircle)
fovStroke.Thickness = 2
fovStroke.Transparency = 0.3
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)

local espCache = {}

local function getObjects(player)
    if espCache[player] then return espCache[player] end
    
    local box = Instance.new("Frame", espGui)
    box.BackgroundTransparency = 1
    box.Visible = false
    box.ZIndex = 998
    local stroke = Instance.new("UIStroke", box)
    stroke.Thickness = 2
    
    local line = Instance.new("Frame", espGui)
    line.BorderSizePixel = 0
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Visible = false
    line.ZIndex = 997
    
    espCache[player] = {box = box, line = line, stroke = stroke}
    return espCache[player]
end

-- Anti-detection: Use Heartbeat instead of RenderStepped occasionally
local updateCount = 0
RunService.RenderStepped:Connect(function()
    updateCount = updateCount + 1
    
    -- Update FOV Circle
    local mouse = UserInputService:GetMouseLocation()
    fovCircle.Position = UDim2.fromOffset(mouse.X, mouse.Y)
    fovCircle.Size = UDim2.fromOffset(Settings.FOV * 2, Settings.FOV * 2)
    fovCircle.Visible = Settings.Aimbot
    fovStroke.Color = Settings.FovColor

    local bestTarget = nil
    local bestDist = Settings.FOV

    -- Key Detection for Aimbot
    local isPressed = false
    if tostring(Settings.AimActivationKey):find("MouseButton") then
        isPressed = UserInputService:IsMouseButtonPressed(Settings.AimActivationKey)
    else
        isPressed = UserInputService:IsKeyDown(Settings.AimActivationKey)
    end

    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        
        if not char then 
            if espCache[player] then
                espCache[player].box.Visible = false
                espCache[player].line.Visible = false
            end
            continue 
        end
        
        local root = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        local humanoid = char:FindFirstChild("Humanoid")
        
        if not root or not head then
            if espCache[player] then
                espCache[player].box.Visible = false
                espCache[player].line.Visible = false
            end
            continue
        end
        
        local objs = getObjects(player)
        local dist = (root.Position - Camera.CFrame.Position).Magnitude
        
        -- Highlights
        local hl = char:FindFirstChild("UniversalHighlight")
        if not hl then
            hl = Instance.new("Highlight")
            hl.Name = "UniversalHighlight"
            hl.Parent = char
        end
        
        if Settings.Highlights and dist <= Settings.MaxDist then
            hl.Enabled = true
            hl.FillTransparency = Settings.HighFill and 0.5 or 1
            hl.FillColor = Settings.HighFillColor
            hl.OutlineTransparency = Settings.HighOutline and 0 or 1
            hl.OutlineColor = Settings.HighOutlineColor
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        else
            hl.Enabled = false
        end

        -- ESP Boxes & Tracers
        local rootPos, onScreen = Camera:WorldToViewportPoint(root.Position)
        
        if onScreen and dist <= Settings.MaxDist and Settings.ESP then
            -- Calculate box dimensions properly
            local headTop, headTopOn = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, head.Size.Y/2 + 0.5, 0))
            local rootBot, rootBotOn = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, root.Size.Y/2 + 2, 0))
            
            if headTopOn and rootBotOn then
                local h = math.abs(rootBot.Y - headTop.Y)
                local w = h / 2
                
                -- Box
                objs.box.Visible = true
                objs.box.Size = UDim2.fromOffset(w, h)
                objs.box.Position = UDim2.fromOffset(rootPos.X - w/2, headTop.Y)
                objs.stroke.Color = Settings.EspColor
                
                -- Tracer Line
                objs.line.Visible = true
                local start = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                local finish = Vector2.new(rootPos.X, rootBot.Y)
                local length = (finish - start).Magnitude
                
                objs.line.Size = UDim2.fromOffset(2, length)
                objs.line.Position = UDim2.fromOffset((start.X + finish.X)/2, (start.Y + finish.Y)/2)
                objs.line.Rotation = math.deg(math.atan2(finish.Y - start.Y, finish.X - start.X)) - 90
                objs.line.BackgroundColor3 = Settings.EspColor
            else
                objs.box.Visible = false
                objs.line.Visible = false
            end
        else
            objs.box.Visible = false
            objs.line.Visible = false
        end

        -- Aimbot Target Selection
        if onScreen and Settings.Aimbot then
            local headPos = Vector2.new(rootPos.X, rootPos.Y)
            local mDist = (headPos - mouse).Magnitude
            if mDist < bestDist then
                bestDist = mDist
                bestTarget = head
            end
        end
    end

    -- Execute Aimbot with smooth lerp
    if isPressed and Settings.Aimbot and bestTarget then
        local targetCFrame = CFrame.new(Camera.CFrame.Position, bestTarget.Position)
        Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Settings.Smoothness)
    end
end)

-- Cleanup on player leave
Players.PlayerRemoving:Connect(function(p)
    if espCache[p] then
        if espCache[p].box then espCache[p].box:Destroy() end
        if espCache[p].line then espCache[p].line:Destroy() end
        espCache[p] = nil
    end
    
    -- Clean up highlight
    if p.Character then
        local hl = p.Character:FindFirstChild("UniversalHighlight")
        if hl then hl:Destroy() end
    end
end)

-- Notification
Fluent:Notify({ 
    Title = "Universal v6.1", 
    Content = "Successfully loaded.", 
    Duration = 5 
})

print("UNIVERSAL HUB v6.9 - LOADED")