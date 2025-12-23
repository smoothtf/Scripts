local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Configuration
local ESP_COLOR = Color3.new(1, 1, 1) -- Pure White
local LINE_THICKNESS = 1.5
local BOX_THICKNESS = 1.5

-- Create the GUI Container
local espGui = Instance.new("ScreenGui")
espGui.Name = "FixedESP_System"
espGui.IgnoreGuiInset = true -- CRITICAL: Fixes offset issues caused by the top bar
espGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Function to create ESP for a single player
local function createESP(player)
	if player == LocalPlayer then return end

	-- 1. Create the Box
	local box = Instance.new("Frame")
	box.Name = player.Name .. "_Box"
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Visible = false
	box.Parent = espGui

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = ESP_COLOR
	boxStroke.Thickness = BOX_THICKNESS
	boxStroke.Parent = box

	-- 2. Create the Tracer Line
	local line = Instance.new("Frame")
	line.Name = player.Name .. "_Line"
	line.BackgroundColor3 = ESP_COLOR
	line.BorderSizePixel = 0
	-- AnchorPoint 0.5, 0.5 makes the position control the exact CENTER of the line
	line.AnchorPoint = Vector2.new(0.5, 0.5) 
	line.Visible = false
	line.Parent = espGui

	-- Update Loop
	local function updateVisuals()
		-- Validation Checks
		if not player.Character then 
			box.Visible = false; line.Visible = false; return 
		end

		local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
		local head = player.Character:FindFirstChild("Head")
		local humanoid = player.Character:FindFirstChild("Humanoid")

		if not rootPart or not head or (humanoid and humanoid.Health <= 0) then
			box.Visible = false; line.Visible = false; return
		end

		-- Get Screen Positions
		local rootPos, rootVis = Camera:WorldToViewportPoint(rootPart.Position)
		-- We use world space offsets to get the top/bottom bounds
		local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0)) 
		local legPos = Camera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, 3, 0))

		if rootVis then
			-- === 1. UPDATE BOX ===
			local height = legPos.Y - headPos.Y
			-- If height is negative (glitch), fix it
			if height < 0 then height = -height end 
			
			local width = height / 1.5 -- Standard aspect ratio

			box.Size = UDim2.fromOffset(width, height)
			box.Position = UDim2.fromOffset(rootPos.X - width/2, headPos.Y)
			box.Visible = true

			-- === 2. UPDATE LINE (Math Fix) ===
			
			-- Start: Top Center of Screen
			local startPoint = Vector2.new(Camera.ViewportSize.X / 2, 0)
			
			-- End: Top Middle of the ESP Box (Head Position)
			local endPoint = Vector2.new(rootPos.X, headPos.Y)

			-- Calculate the Center Point (Midpoint) between Start and End
			local centerPoint = (startPoint + endPoint) / 2
			
			-- Calculate Distance (Length of line)
			local distance = (endPoint - startPoint).Magnitude
			
			-- Calculate Angle
			-- We assume the line is vertical (0 degrees), so we offset by -90 for correct rotation
			local angle = math.deg(math.atan2(endPoint.Y - startPoint.Y, endPoint.X - startPoint.X)) - 90

			-- Apply to UI
			line.Position = UDim2.fromOffset(centerPoint.X, centerPoint.Y)
			line.Size = UDim2.fromOffset(LINE_THICKNESS, distance)
			line.Rotation = angle
			line.Visible = true
		else
			-- Off Screen
			box.Visible = false
			line.Visible = false
		end
	end

	local connection = RunService.RenderStepped:Connect(updateVisuals)

	player.AncestryChanged:Connect(function()
		if not player:IsDescendantOf(game) then
			connection:Disconnect()
			box:Destroy()
			line:Destroy()
		end
	end)
end

-- Init
for _, p in pairs(Players:GetPlayers()) do
	createESP(p)
end
Players.PlayerAdded:Connect(createESP)