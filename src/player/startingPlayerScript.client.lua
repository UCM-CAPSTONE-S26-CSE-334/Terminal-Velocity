local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local PlayerModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
local uiCreation = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("uiCreation"))
local camera = workspace.CurrentCamera

-- Grab UI elements That I made Manually
local playScreenGui = playerGui:WaitForChild("playScreenGui")
local playScreenFrame = playScreenGui:WaitForChild("playScreenFrame")
local totalProgressFrame = playScreenFrame:WaitForChild("totalProgressFrame")
local currentProgressFrame = playScreenFrame:WaitForChild("currentProgressFrame")
local playButton = playScreenFrame:WaitForChild("playButton")
local gameLoadProgressText = playScreenFrame:WaitForChild("gameLoadProgressText")
local gameTitleText = playScreenFrame:WaitForChild("gameTitleText")

-- Game Constants
local MAX_ACCEL = 20
local MAX_SPEED = 50
local currentSpeed = 0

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

-- Function that Handles the Game Starting Logic. The core of the game
local function startGame()
	-- Create UI via the modules I specified
	local slider = uiCreation.createSpeedSlider(playerGui)
	local velocityLabel, accelLabel = uiCreation.createVelAccelDisplay(playerGui)

	-- Acceleration Slider Dragging Logic
	local dragging = false
	local accelValue = 0

    -- Functions that Handle the Slider Logic On The Different Inputs
	local function updateSlider(inputY)
		local trackAbsPos = slider.track.AbsolutePosition.Y
		local trackAbsSize = slider.track.AbsoluteSize.Y

		local raw = math.clamp((inputY - trackAbsPos) / trackAbsSize, 0, 1)
		accelValue = 1 - (raw * 2)

		slider.knob.Position = UDim2.new(0.5, 0, raw, 0)

		if accelValue >= 0 then
			slider.fill.AnchorPoint = Vector2.new(0, 1)
			slider.fill.Position = UDim2.new(0, 0, 0.5, 0)
			slider.fill.Size = UDim2.new(1, 0, 0.5 - raw, 0)
			slider.fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
		else
			slider.fill.AnchorPoint = Vector2.new(0, 0)
			slider.fill.Position = UDim2.new(0, 0, 0.5, 0)
			slider.fill.Size = UDim2.new(1, 0, raw - 0.5, 0)
			slider.fill.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
		end
	end

	slider.knob.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
		end
	end)

	slider.track.InputBegan:Connect(function(input)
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

    -- Function To Setup the physics interaction using current Speed calculated via the slider accelValue changes
	local function setupBallMovement(character)
        -- Original Setup of the Body Velocity Instance. Body Velocity allows for gravity to act on you and since we don't change the y accel gravity is created
		local hrp = character:WaitForChild("HumanoidRootPart")

		local facingDir = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z).Unit -- No Y value for gravity

		local bodyVel = Instance.new("BodyVelocity")
		bodyVel.MaxForce = Vector3.new(10000, 0, 10000)
		bodyVel.Velocity = Vector3.zero
		bodyVel.P = 1250
		bodyVel.Parent = hrp

        -- This is where the real magic happens and the movement is being updated on every physics render
		local moveConnection
		moveConnection = RunService.Heartbeat:Connect(function(dt)
			if not hrp or not hrp.Parent then
				moveConnection:Disconnect()
				return
			end

			currentSpeed = currentSpeed + (accelValue * MAX_ACCEL * dt)
			currentSpeed = math.clamp(currentSpeed, -MAX_SPEED, MAX_SPEED)

			bodyVel.Velocity = facingDir * currentSpeed

			velocityLabel.Text = string.format("%.1f studs/s", currentSpeed)
			accelLabel.Text = string.format("%.1f studs/s²", accelValue * MAX_ACCEL)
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