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

-- Gyroscope Constants
local TURN_SPEED = 2.5       -- radians/sec at full tilt (bumped up to complement the curve)
local TILT_DEADZONE = 0.03   -- smaller deadzone so light tilts register
local TILT_CURVE = 0.6       -- power curve exponent: <1 = sensitive to small tilts, >1 = sluggish
local TILT_MAX_INPUT = 0.7   -- gravity value that maps to full turn (≈45° tilt)
local tiltValue = 0          -- -1 to 1, driven by gyroscope sensor
local tiltOffset = 0         -- baseline offset set by calibration button
local rawTilt = 0            -- unprocessed gravity value, stored so calibration can snapshot it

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

-- Takes the button as a parameter so it doesn't depend on outer scope
local function resetGyroscope(button)
	-- Snapshot the current raw tilt as the new zero point
	tiltOffset = rawTilt
	tiltValue = 0

	-- Brief visual feedback so the player knows it registered
	button.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
	button.Text = "Calibrated!"
	task.delay(0.5, function()
		button.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
		button.Text = "Zero Gyro"
	end)
end

-- Function that Handles the Game Starting Logic. The core of the game
local function startGame()
	-- Create UI via the modules I specified
	local slider = uiCreation.createSpeedSlider(playerGui)
	local velocityLabel, accelLabel = uiCreation.createVelAccelDisplay(playerGui)
	local calibrateButton = uiCreation.createZeroGyroscopeButton(playerGui)

	resetGyroscope(calibrateButton)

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

    -- End of acceleration slider logic functions

	-- GYROSCOPE SETUP: Use gravity to detect left/right tilt
	if UserInputService.GyroscopeEnabled then
		UserInputService.DeviceGravityChanged:Connect(function(gravity)
			rawTilt = gravity.Position.Z
			local adjusted = rawTilt - tiltOffset

			-- Apply deadzone
			if math.abs(adjusted) < TILT_DEADZONE then
				tiltValue = 0
			else
				-- Remove deadzone from the value so response starts at 0, not at a jump
				local sign = if adjusted >= 0 then 1 else -1
				local magnitude = math.abs(adjusted) - TILT_DEADZONE

				-- Normalize to 0-1 range based on max expected tilt
				local normalized = math.clamp(magnitude / (TILT_MAX_INPUT - TILT_DEADZONE), 0, 1)

				-- Apply power curve: exponent < 1 makes small tilts more sensitive
				-- e.g. with TILT_CURVE=0.6: a 25% tilt produces ~43% turn rate
				local curved = normalized ^ TILT_CURVE

				tiltValue = sign * curved
			end
		end)
	end

    -- Call the resetGyroscope function whenever the calibrate ui button is clicked
	calibrateButton.MouseButton1Click:Connect(function()
		resetGyroscope(calibrateButton)
	end)

	-- Function To Setup the physics interaction
	local function setupBallMovement(character)
		local hrp = character:WaitForChild("HumanoidRootPart")

		-- Initialize facing angle from the character's current orientation
		local look = hrp.CFrame.LookVector
		local facingAngle = math.atan2(look.X, look.Z)

		local bodyVel = Instance.new("BodyVelocity")
		bodyVel.MaxForce = Vector3.new(10000, 0, 10000)
		bodyVel.Velocity = Vector3.zero
		bodyVel.P = 1250
		bodyVel.Parent = hrp

		-- Lock the character's rotation so BodyVelocity doesn't spin it
		-- We'll control orientation ourselves via CFrame
		local bodyGyro = Instance.new("BodyGyro")
		bodyGyro.MaxTorque = Vector3.new(0, 50000, 0) -- Only constrain Y rotation
		bodyGyro.P = 10000
		bodyGyro.D = 500

		-- Set the correct orientation immediately so it doesn't snap to default +Z facing
		local initDir = Vector3.new(look.X, 0, look.Z).Unit
		bodyGyro.CFrame = CFrame.new(Vector3.zero, initDir)
		bodyGyro.Parent = hrp

		local smoothedTilt = 0
		local TILT_SMOOTHING = 15 -- higher = snappier response, lower = smoother but laggier

		local moveConnection
        -- Constantly Running Event that is updating all the values in real time as inputs are being processed from acceleration bar and gyroscope sensor
		moveConnection = RunService.Heartbeat:Connect(function(dt)
			if not hrp or not hrp.Parent then
				moveConnection:Disconnect()
				return
			end

			-- Update speed from the acceleration slider
			currentSpeed = currentSpeed + (accelValue * MAX_ACCEL * dt)

			-- No reverse: if speed would go negative, clamp to 0 and reset the slider
			if currentSpeed < 0 then
				currentSpeed = 0
				accelValue = 0
				slider.knob.Position = UDim2.new(0.5, 0, 0.5, 0)
				slider.fill.Size = UDim2.new(1, 0, 0, 0)
			end
			currentSpeed = math.clamp(currentSpeed, 0, MAX_SPEED)

			-- Smooth the tilt so returning to center eases out cleanly
			local tiltSmoothing = 1 - math.exp(-TILT_SMOOTHING * dt)
			smoothedTilt = smoothedTilt + (tiltValue - smoothedTilt) * tiltSmoothing

			-- Kill residual drift: if the raw target is zero and smoothed is near zero, snap to zero
			if tiltValue == 0 and math.abs(smoothedTilt) < 0.01 then
				smoothedTilt = 0
			end

			-- Steer using gyroscope tilt
			-- Only steer when actually moving, otherwise turning in place feels odd
			if math.abs(currentSpeed) > 0.5 then
				-- Flip steering direction when going backwards so it feels natural
				local steerSign = if currentSpeed >= 0 then -1 else 1
				facingAngle = facingAngle + (smoothedTilt * TURN_SPEED * steerSign * dt)
			end

			-- Build the facing direction from the angle
			local facingDir = Vector3.new(math.sin(facingAngle), 0, math.cos(facingAngle))

			-- Apply velocity
			bodyVel.Velocity = facingDir * currentSpeed

			-- Rotate the character to face movement direction via BodyGyro
			bodyGyro.CFrame = CFrame.new(Vector3.zero, facingDir)

			-- Update HUD
			velocityLabel.Text = string.format("%.1f studs/s", currentSpeed)
			accelLabel.Text = string.format("%.1f studs/s²", accelValue * MAX_ACCEL)
		end)
	end

	local character = player.Character
	if character then
        -- Need to call this for final setup of the game
		setupBallMovement(character)
	end

	player.CharacterAdded:Connect(function(newCharacter)
        -- Call the final setup step again every time character dies/refreshed since they lost the setup steps on death
		setupBallMovement(newCharacter)
	end)
end

-- Handle play button logic along with making sure player is playing on mobile and has a gyroscope
playButton.MouseButton1Click:Connect(function()
	local isMobile = UserInputService.TouchEnabled
		and not UserInputService.KeyboardEnabled
		and not UserInputService.GamepadEnabled

	if not isMobile then
		gameLoadProgressText.Visible = true
		gameLoadProgressText.Text = "This game is only playable on mobile devices!"
		playButton.Visible = false
	elseif not UserInputService.GyroscopeEnabled then
		gameLoadProgressText.Visible = true
		gameLoadProgressText.Text = "A gyroscope is required to play this game!"
		playButton.Visible = false
	else
		playScreenGui.Enabled = false
		startGame()
	end
end)