local uiCreation = {}

-- Handles the creation of the speed slider itself
function uiCreation.createSpeedSlider(playerGui)
	-- Every ui needs a screengui to function
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SpeedSliderGui"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	-- Track (vertical bar on the left side)
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0, 40, 0.5, 0)
	track.Size = UDim2.new(0, 30, 0.8, 0)
	track.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	track.BorderSizePixel = 0
	track.Parent = screenGui

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(0, 5)
	trackCorner.Parent = track

	-- Fill bar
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

	-- Knob
	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new(0.5, 0, 0.5, 0)
	knob.Size = UDim2.new(0, 36, 0, 20)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.Parent = track

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(0, 4)
	knobCorner.Parent = knob

	return {
		screenGui = screenGui,
		track = track,
		fill = fill,
		knob = knob,
	}
end

-- This function builds the velocity and acceleration ui displays that are modified in real time. This will likely be half replaced in the future
function uiCreation.createVelAccelDisplay(playerGui)
	local screenGui = playerGui:FindFirstChild("SpeedSliderGui")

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

	local accelLabel = Instance.new("TextLabel")
	accelLabel.Name = "AccelDisplay"
	accelLabel.AnchorPoint = Vector2.new(0.5, 0)
	accelLabel.Position = UDim2.new(0.5, 0, 0, 68)
	accelLabel.Size = UDim2.new(0, 200, 0, 30)
	accelLabel.BackgroundTransparency = 0.5
	accelLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	accelLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
	accelLabel.Font = Enum.Font.Gotham
	accelLabel.TextSize = 16
	accelLabel.Text = "0.0 studs/s²"
	accelLabel.Parent = screenGui

	local accelCorner = Instance.new("UICorner")
	accelCorner.CornerRadius = UDim.new(0, 8)
	accelCorner.Parent = accelLabel

	return velocityLabel, accelLabel
end

-- Creates the button that zero's the gyroscope
function uiCreation.createZeroGyroscopeButton(playerGui)
	local calibrateButton = Instance.new("TextButton")
	calibrateButton.Name = "CalibrateButton"
	calibrateButton.Size = UDim2.new(0, 120, 0, 50)
	calibrateButton.Position = UDim2.new(1, -130, 0, 10)
	calibrateButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	calibrateButton.BackgroundTransparency = 0.3
	calibrateButton.Text = "Zero Gyro"
	calibrateButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	calibrateButton.TextScaled = true
	calibrateButton.Font = Enum.Font.GothamBold
	calibrateButton.BorderSizePixel = 0

	local calibrateCorner = Instance.new("UICorner")
	calibrateCorner.CornerRadius = UDim.new(0, 8)
	calibrateCorner.Parent = calibrateButton

	local calibrateGui = Instance.new("ScreenGui")
	calibrateGui.Name = "CalibrateGui"
	calibrateGui.ResetOnSpawn = false
	calibrateGui.Parent = playerGui
	calibrateButton.Parent = calibrateGui

	return calibrateButton
end

return uiCreation