local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Config
local AIM_FOV = 250
local SMOOTHNESS = 0.7 
local toggles = { aimbot = true }

-- UI Setup
local screenGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
screenGui.Name = "AimbotSystem"
screenGui.IgnoreGuiInset = true

-- FOV Circle
local fovCircle = Instance.new("Frame", screenGui)
fovCircle.Size = UDim2.fromOffset(AIM_FOV * 2, AIM_FOV * 2)
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = toggles.aimbot

local fStroke = Instance.new("UIStroke", fovCircle)
fStroke.Color = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)

-- Notification Function
local function notify(text, color)
    local notif = Instance.new("TextLabel")
    notif.Size = UDim2.new(0, 200, 0, 40)
    notif.Position = UDim2.new(1, 20, 0.8, 0) -- Starts off-screen
    notif.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    notif.TextColor3 = color or Color3.new(1, 1, 1)
    notif.Text = text
    notif.Font = Enum.Font.GothamBold
    notif.TextSize = 14
    notif.Parent = screenGui
    
    local corner = Instance.new("UICorner", notif)
    corner.CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", notif)
    stroke.Color = color or Color3.new(1,1,1)
    stroke.Thickness = 1.5

    -- Animation: Slide in, wait, fade out
    notif:TweenPosition(UDim2.new(1, -220, 0.8, 0), "Out", "Quad", 0.4, true)
    
    task.delay(2, function()
        local tween = TweenService:Create(notif, TweenInfo.new(0.5), {TextTransparency = 1, BackgroundTransparency = 1})
        TweenService:Create(stroke, TweenInfo.new(0.5), {Transparency = 1}):Play()
        tween:Play()
        tween.Completed:Connect(function() notif:Destroy() end)
    end)
end

-- Target Finder
local function getClosestPlayer()
    local target = nil
    local dist = AIM_FOV
    local mouseLoc = UserInputService:GetMouseLocation()

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local head = p.Character:FindFirstChild("Head")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            
            if head and hum and hum.Health > 0 then
                local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local mouseDist = (Vector2.new(screenPos.X, screenPos.Y) - mouseLoc).Magnitude
                    if mouseDist < dist then
                        dist = mouseDist
                        target = head
                    end
                end
            end
        end
    end
    return target
end

-- Main Loop
RunService.RenderStepped:Connect(function()
    local mouseLoc = UserInputService:GetMouseLocation()
    fovCircle.Position = UDim2.fromOffset(mouseLoc.X, mouseLoc.Y)
    fovCircle.Visible = toggles.aimbot

    if toggles.aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = getClosestPlayer()
        if target then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, target.Position), SMOOTHNESS)
        end
    end
end)

-- Toggle Logic
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.F3 then
        toggles.aimbot = not toggles.aimbot
        if toggles.aimbot then
            notify("Aimbot: ENABLED", Color3.fromRGB(100, 255, 100))
        else
            notify("Aimbot: DISABLED", Color3.fromRGB(255, 100, 100))
        end
    end
end)

-- Initial Load Notification
notify("Aimbot Loaded Successfully", Color3.fromRGB(100, 200, 255))