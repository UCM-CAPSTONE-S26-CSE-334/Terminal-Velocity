local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local PlayerModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
local camera = workspace.CurrentCamera

-- Grab UI elements
local playScreenGui = playerGui:WaitForChild("playScreenGui")
local playScreenFrame = playScreenGui:WaitForChild("playScreenFrame")
local totalProgressFrame = playScreenFrame:WaitForChild("totalProgressFrame")
local currentProgressFrame = playScreenFrame:WaitForChild("currentProgressFrame")
local playButton = playScreenFrame:WaitForChild("playButton")
local gameLoadProgressText = playScreenFrame:WaitForChild("gameLoadProgressText")
local gameTitleText = playScreenFrame:WaitForChild("gameTitleText")

-- Turn off player movement (More specifically mobile)
PlayerModule:GetControls():Disable()

-- Allows me to enable the playerScreen on run so I don't have to constantly see it
playScreenGui.Enabled = true

-- Gather all assets to preload
local assets = game:GetDescendants()
local totalAssets = #assets
local loadedAssets = 0

-- Preload assets one by one so we can track progress
ContentProvider:PreloadAsync(assets, function(assetId, status)
	loadedAssets += 1

	local progress = loadedAssets / totalAssets
	currentProgressFrame.Size = UDim2.new(
		totalProgressFrame.Size.X.Scale * progress,
		totalProgressFrame.Size.X.Offset * progress,
		totalProgressFrame.Size.Y.Scale,
		totalProgressFrame.Size.Y.Offset
	)

	gameLoadProgressText.Text = string.format("Loading... %d%%", math.floor(progress * 100))
end)

-- Loading complete — hide progress elements, show play button
gameLoadProgressText.Visible = false
currentProgressFrame.Visible = false
totalProgressFrame.Visible = false
playButton.Visible = true

-- ============================================================
-- GAME START (called after play button is pressed)
-- ============================================================
local function startGame()
	-- ==========================
	-- SLIDER UI CREATION
	-- ==========================
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SpeedSliderGui"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	-- Track (vertical bar on the left side)
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0, 40, 0.5, 0) -- left side, vertically centered
	track.Size = UDim2.new(0, 10, 0.4, 0)
	track.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	track.BorderSizePixel = 0
	track.Parent = screenGui

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(0, 5)
	trackCorner.Parent = track

	-- Fill bar (extends from center based on acceleration direction)
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.AnchorPoint = Vector2.new(0, 1)
	fill.Position = UDim2.new(0, 0, 0.5, 0)
	fill.Size = UDim2.new(1, 0, 0, 0)
	fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
	fill.BorderSizePixel = 0
	fill.Parent = track

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 5)
	fillCorner.Parent = fill

	-- Knob (draggable handle)
	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new(0.5, 0, 0.5, 0) -- starts at center (0 acceleration)
	knob.Size = UDim2.new(0, 30, 0, 30)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.Parent = track

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	-- Center line (visual indicator for zero point)
	local centerLine = Instance.new("Frame")
	centerLine.Name = "CenterLine"
	centerLine.AnchorPoint = Vector2.new(0.5, 0.5)
	centerLine.Position = UDim2.new(0.5, 0, 0.5, 0)
	centerLine.Size = UDim2.new(3, 0, 0, 2)
	centerLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	centerLine.BorderSizePixel = 0
	centerLine.Parent = track

	-- Velocity display at top center
	local velocityLabel = Instance.new("TextLabel")
	velocityLabel.Name = "VelocityDisplay"
	velocityLabel.AnchorPoint = Vector2.new(0.5, 0)
	velocityLabel.Position = UDim2.new(0.5, 0, 0, 20)
	velocityLabel.Size = UDim2.new(0, 200, 0, 40)
	velocityLabel.BackgroundTransparency = 0.5
	velocityLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	velocityLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	velocityLabel.Font = Enum.Font.GothamBold
	velocityLabel.TextSize = 20
	velocityLabel.Text = "0.0 studs/s"
	velocityLabel.Parent = screenGui

	local velocityCorner = Instance.new("UICorner")
	velocityCorner.CornerRadius = UDim.new(0, 8)
	velocityCorner.Parent = velocityLabel

	-- ==========================
	-- SLIDER DRAG LOGIC
	-- ==========================
	local dragging = false
	local accelValue = 0 -- -1 to 1 (center = 0)

	local function updateSlider(inputY)
		local trackAbsPos = track.AbsolutePosition.Y
		local trackAbsSize = track.AbsoluteSize.Y

		-- Map to -1 (top) to 1 (bottom), then invert so up = positive accel
		local raw = math.clamp((inputY - trackAbsPos) / trackAbsSize, 0, 1)
		accelValue = 1 - (raw * 2) -- top = 1, center = 0, bottom = -1

		-- Knob follows input position
		knob.Position = UDim2.new(0.5, 0, raw, 0)

		-- Fill extends from center toward the knob
		if accelValue >= 0 then
			-- Positive: fill grows upward from center
			fill.AnchorPoint = Vector2.new(0, 1)
			fill.Position = UDim2.new(0, 0, 0.5, 0)
			fill.Size = UDim2.new(1, 0, 0.5 - raw, 0)
			fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
		else
			-- Negative: fill grows downward from center
			fill.AnchorPoint = Vector2.new(0, 0)
			fill.Position = UDim2.new(0, 0, 0.5, 0)
			fill.Size = UDim2.new(1, 0, raw - 0.5, 0)
			fill.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
		end
	end

	knob.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
		end
	end)

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			updateSlider(input.Position.Y)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			updateSlider(input.Position.Y)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)

	-- ==========================
	-- BALL MOVEMENT
	-- ==========================
	local MAX_ACCEL = 30 -- Acceleration rate in studs/s²
	local MAX_SPEED = 80 -- Speed cap in studs/s
	local currentSpeed = 0

	local function setupBallMovement(character)
		local hrp = character:WaitForChild("HumanoidRootPart")

		local attachment = Instance.new("Attachment")
		attachment.Parent = hrp

		local linearVelocity = Instance.new("LinearVelocity")
		linearVelocity.Attachment0 = attachment
		linearVelocity.MaxForce = 10000
		linearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
		linearVelocity.Parent = hrp

		local moveConnection
		moveConnection = RunService.Heartbeat:Connect(function(dt)
			if not hrp or not hrp.Parent then
				moveConnection:Disconnect()
				return
			end

			-- Apply acceleration to current speed
			currentSpeed = currentSpeed + (accelValue * MAX_ACCEL * dt)
			currentSpeed = math.clamp(currentSpeed, -MAX_SPEED, MAX_SPEED)

			-- Get camera forward direction projected onto the ground
			local camLook = camera.CFrame.LookVector
			local flatDirection = Vector3.new(camLook.X, 0, camLook.Z).Unit

			linearVelocity.VectorVelocity = flatDirection * currentSpeed

			-- Update velocity display
			velocityLabel.Text = string.format("%.1f studs/s", currentSpeed)
		end)
	end

	local character = player.Character
	if character then
		setupBallMovement(character)
	end

	player.CharacterAdded:Connect(function(newCharacter)
		setupBallMovement(newCharacter)
	end)
end

-- Handle play button logic along with making sure player is playing on mobile
playButton.MouseButton1Click:Connect(function()
	local isMobile = UserInputService.TouchEnabled
		and not UserInputService.KeyboardEnabled
		and not UserInputService.GamepadEnabled

	if isMobile then
		playScreenGui.Enabled = false
		startGame()
	else
		gameLoadProgressText.Visible = true
		gameLoadProgressText.Text = "This game is only playable on mobile devices!"
		playButton.Visible = false
	end
end)