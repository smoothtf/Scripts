local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Configuration
local ESP_COLOR = Color3.new(1, 1, 1)
local LINE_THICKNESS = 1.5
local BOX_THICKNESS = 1.5

-- State (Toggles)
local toggles = {
    highlight = true,
    visuals = true -- Controls both Box and Line
}

-- Drawing Container
local espGui = Instance.new("ScreenGui")
espGui.Name = "ESP_Drawings"
espGui.ResetOnSpawn = false
espGui.IgnoreGuiInset = true
espGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local function createESP(player)
    if player == LocalPlayer then return end

    -- Internal function to handle character loading/respawning
    local function setupCharacter(char)
        local root = char:WaitForChild("HumanoidRootPart", 10)
        local head = char:WaitForChild("Head", 10)
        if not root or not head then return end

        -- 1. Create Highlight
        local hl = Instance.new("Highlight")
        hl.FillColor = ESP_COLOR
        hl.OutlineColor = ESP_COLOR
        hl.FillTransparency = 0.5
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = char
        hl.Parent = char

        -- 2. Create Box
        local box = Instance.new("Frame", espGui)
        box.BackgroundTransparency = 1
        box.Visible = false
        local stroke = Instance.new("UIStroke", box)
        stroke.Color = ESP_COLOR
        stroke.Thickness = BOX_THICKNESS

        -- 3. Create Line
        local line = Instance.new("Frame", espGui)
        line.BackgroundColor3 = ESP_COLOR
        line.BorderSizePixel = 0
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.Visible = false

        local connection
        connection = RunService.RenderStepped:Connect(function()
            -- Cleanup if character or player is gone
            if not char or not char.Parent or not player.Parent then
                box:Destroy()
                line:Destroy()
                hl:Destroy()
                connection:Disconnect()
                return
            end

            -- Highlight Toggle
            hl.Enabled = toggles.highlight

            -- Visuals (Box/Line) Logic
            local rPos, onScreen = Camera:WorldToViewportPoint(root.Position)
            if onScreen and toggles.visuals then
                local hPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 1, 0))
                local lPos = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
                
                -- Box
                local h = math.abs(lPos.Y - hPos.Y)
                box.Size = UDim2.fromOffset(h / 1.5, h)
                box.Position = UDim2.fromOffset(rPos.X - (h/1.5)/2, hPos.Y)
                box.Visible = true

                -- Line (Bottom Center to Character)
                local start = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                local endP = Vector2.new(rPos.X, hPos.Y)
                line.Size = UDim2.fromOffset(LINE_THICKNESS, (endP - start).Magnitude)
                line.Position = UDim2.fromOffset((start.X + endP.X)/2, (start.Y + endP.Y)/2)
                line.Rotation = math.deg(math.atan2(endP.Y - start.Y, endP.X - start.X)) - 90
                line.Visible = true
            else
                box.Visible = false
                line.Visible = false
            end
        end)
    end

    -- Handle existing character or wait for new one
    if player.Character then
        task.spawn(setupCharacter, player.Character)
    end
    player.CharacterAdded:Connect(setupCharacter)
end

-- Input Handling
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.H then
        toggles.highlight = not toggles.highlight
    elseif input.KeyCode == Enum.KeyCode.E then
        toggles.visuals = not toggles.visuals
    end
end)

-- BOILERPLATE START: This part ensures NO player is missed
for _, player in pairs(Players:GetPlayers()) do
    task.spawn(createESP, player)
end
Players.PlayerAdded:Connect(createESP)