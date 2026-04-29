local uiCreation = {}

-- Handles the creation of the speed slider itself
function uiCreation.createSpeedSlider(playerGui)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SpeedSliderGui"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	local track = Instance.new("Frame")
	track.Name = "Track"
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0, 40, 0.5, 0)
	track.Size = UDim2.new(0, 30, 0.8, 0)
	track.BackgroundColor3 = Color3.fromRGB(22, 25, 38)
	track.BorderSizePixel = 0
	track.Parent = screenGui

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(0, 5)
	trackCorner.Parent = track

	local trackStroke = Instance.new("UIStroke")
	trackStroke.Color = Color3.fromRGB(255, 255, 255)
	trackStroke.Thickness = 1
	trackStroke.Transparency = 0.88
	trackStroke.Parent = track

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.AnchorPoint = Vector2.new(0, 1)
	fill.Position = UDim2.new(0, 0, 0.5, 0)
	fill.Size = UDim2.new(1, 0, 0, 0)
	fill.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
	fill.BorderSizePixel = 0
	fill.Parent = track

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 5)
	fillCorner.Parent = fill

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new(0.5, 0, 0.5, 0)
	knob.Size = UDim2.new(0, 36, 0, 20)
	knob.BackgroundColor3 = Color3.fromRGB(228, 232, 248)
	knob.BorderSizePixel = 0
	knob.Parent = track

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(0, 4)
	knobCorner.Parent = knob

	local knobStroke = Instance.new("UIStroke")
	knobStroke.Color = Color3.fromRGB(59, 130, 246)
	knobStroke.Thickness = 1.5
	knobStroke.Transparency = 0.4
	knobStroke.Parent = knob

	return {
		screenGui = screenGui,
		track = track,
		fill = fill,
		knob = knob,
	}
end

-- Builds the velocity and acceleration UI displays
function uiCreation.createVelAccelDisplay(playerGui)
	local BG      = Color3.fromRGB(16, 18, 28)
	local AMBER   = Color3.fromRGB(245, 158, 11)
	local TEXT_HI = Color3.fromRGB(235, 235, 245)
	local TEXT_MID = Color3.fromRGB(155, 157, 178)

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "VelAccelGui"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 10
	screenGui.Parent = playerGui

	local velocityLabel = Instance.new("TextLabel")
	velocityLabel.Name = "VelocityDisplay"
	velocityLabel.AnchorPoint = Vector2.new(0.5, 0)
	velocityLabel.Position = UDim2.new(0.5, 0, 0, 20)
	velocityLabel.Size = UDim2.new(0, 200, 0, 40)
	velocityLabel.BackgroundTransparency = 0.08
	velocityLabel.BackgroundColor3 = BG
	velocityLabel.TextColor3 = TEXT_HI
	velocityLabel.Font = Enum.Font.GothamBold
	velocityLabel.TextSize = 20
	velocityLabel.Text = "0.0 studs/s"
	velocityLabel.Parent = screenGui

	local velocityCorner = Instance.new("UICorner")
	velocityCorner.CornerRadius = UDim.new(0, 8)
	velocityCorner.Parent = velocityLabel

	local velocityStroke = Instance.new("UIStroke")
	velocityStroke.Color = AMBER
	velocityStroke.Thickness = 1
	velocityStroke.Transparency = 0.5
	velocityStroke.Parent = velocityLabel

	local velocityPadding = Instance.new("UIPadding")
	velocityPadding.PaddingLeft = UDim.new(0, 12)
	velocityPadding.PaddingRight = UDim.new(0, 12)
	velocityPadding.Parent = velocityLabel

	local accelLabel = Instance.new("TextLabel")
	accelLabel.Name = "AccelDisplay"
	accelLabel.AnchorPoint = Vector2.new(0.5, 0)
	accelLabel.Position = UDim2.new(0.5, 0, 0, 68)
	accelLabel.Size = UDim2.new(0, 200, 0, 30)
	accelLabel.BackgroundTransparency = 0.08
	accelLabel.BackgroundColor3 = BG
	accelLabel.TextColor3 = TEXT_MID
	accelLabel.Font = Enum.Font.Gotham
	accelLabel.TextSize = 16
	accelLabel.Text = "0.0 studs/s²"
	accelLabel.Parent = screenGui

	local accelCorner = Instance.new("UICorner")
	accelCorner.CornerRadius = UDim.new(0, 8)
	accelCorner.Parent = accelLabel

	local accelStroke = Instance.new("UIStroke")
	accelStroke.Color = AMBER
	accelStroke.Thickness = 1
	accelStroke.Transparency = 0.65
	accelStroke.Parent = accelLabel

	local accelPadding = Instance.new("UIPadding")
	accelPadding.PaddingLeft = UDim.new(0, 12)
	accelPadding.PaddingRight = UDim.new(0, 12)
	accelPadding.Parent = accelLabel

	return velocityLabel, accelLabel
end

-- Creates the button that zeros the gyroscope (bottom-right)
function uiCreation.createZeroGyroscopeButton(playerGui)
	local calibrateButton = Instance.new("TextButton")
	calibrateButton.Name = "CalibrateButton"
	calibrateButton.Size = UDim2.new(0, 120, 0, 50)
	calibrateButton.Position = UDim2.new(1, -130, 1, -60)
	calibrateButton.BackgroundColor3 = Color3.fromRGB(22, 25, 38)
	calibrateButton.BackgroundTransparency = 0.05
	calibrateButton.Text = "Zero Gyro"
	calibrateButton.TextColor3 = Color3.fromRGB(200, 202, 222)
	calibrateButton.TextScaled = true
	calibrateButton.Font = Enum.Font.GothamBold
	calibrateButton.BorderSizePixel = 0
	calibrateButton.AutoButtonColor = true

	local calibrateCorner = Instance.new("UICorner")
	calibrateCorner.CornerRadius = UDim.new(0, 8)
	calibrateCorner.Parent = calibrateButton

	local calibrateStroke = Instance.new("UIStroke")
	calibrateStroke.Color = Color3.fromRGB(255, 255, 255)
	calibrateStroke.Thickness = 1
	calibrateStroke.Transparency = 0.82
	calibrateStroke.Parent = calibrateButton

	local calibrateGui = Instance.new("ScreenGui")
	calibrateGui.Name = "CalibrateGui"
	calibrateGui.ResetOnSpawn = false
	calibrateGui.IgnoreGuiInset = true
	calibrateGui.Parent = playerGui
	calibrateButton.Parent = calibrateGui

	return calibrateButton
end

-- Creates a 3D isometric force visualizer in the top-right corner
-- Lines grow outward from the origin along each axis based on force magnitude
function uiCreation.createForceVisualizer(playerGui)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ForceVisualizerGui"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Parent = playerGui

	local SIZE = 180
	local ORIGIN_X = SIZE / 2
	local ORIGIN_Y = SIZE * 0.58
	local AXIS_LEN = 55
	local GRID_COUNT = 4

	-- Isometric axis definitions
	-- X: lower-right at 30° below horizontal
	-- Y: straight up
	-- Z: lower-left at 150° from horizontal
	local axisInfo = {
		{ name = "X", angle = 30,  color = Color3.fromRGB(248, 113, 113) },
		{ name = "Y", angle = -90, color = Color3.fromRGB(74, 222, 128) },
		{ name = "Z", angle = 150, color = Color3.fromRGB(96, 165, 250) },
	}

	local function dirVec(angleDeg)
		local r = math.rad(angleDeg)
		return math.cos(r), math.sin(r)
	end

	local xDx, xDy = dirVec(30)
	local yDx, yDy = dirVec(-90)
	local zDx, zDy = dirVec(150)

	-- Container (graph area + readout area below)
	local container = Instance.new("Frame")
	container.Name = "ForceContainer"
	container.AnchorPoint = Vector2.new(1, 0)
	container.Position = UDim2.new(1, -10, 0, 10)
	container.Size = UDim2.new(0, SIZE, 0, SIZE + 52)
	container.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
	container.BackgroundTransparency = 0.08
	container.BorderSizePixel = 0
	container.Parent = screenGui

	local containerCorner = Instance.new("UICorner")
	containerCorner.CornerRadius = UDim.new(0, 10)
	containerCorner.Parent = container

	local containerStroke = Instance.new("UIStroke")
	containerStroke.Color = Color3.fromRGB(255, 255, 255)
	containerStroke.Thickness = 1
	containerStroke.Transparency = 0.9
	containerStroke.Parent = container

	-- Title
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 18)
	title.Position = UDim2.new(0, 0, 0, 4)
	title.BackgroundTransparency = 1
	title.Text = "FORCES"
	title.TextColor3 = Color3.fromRGB(85, 90, 125)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 11
	title.Parent = container

	-- Helper: create a thin line frame from a point at an angle
	local function makeLine(sx, sy, length, angleDeg, thickness, color, transparency)
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0, 0.5)
		line.Position = UDim2.new(0, sx, 0, sy)
		line.Size = UDim2.new(0, length, 0, thickness)
		line.Rotation = angleDeg
		line.BackgroundColor3 = color
		line.BackgroundTransparency = transparency
		line.BorderSizePixel = 0
		line.Parent = container
		return line
	end

	local gridColor = Color3.fromRGB(40, 45, 68)

	-- Floor grid (XZ plane)
	for i = 0, GRID_COUNT do
		local frac = i / GRID_COUNT
		local sx = ORIGIN_X + zDx * AXIS_LEN * frac
		local sy = ORIGIN_Y + zDy * AXIS_LEN * frac
		makeLine(sx, sy, AXIS_LEN, 30, 1, gridColor, 0.5)

		sx = ORIGIN_X + xDx * AXIS_LEN * frac
		sy = ORIGIN_Y + xDy * AXIS_LEN * frac
		makeLine(sx, sy, AXIS_LEN, 150, 1, gridColor, 0.5)
	end

	-- Back wall grid (YX plane)
	for i = 0, GRID_COUNT do
		local frac = i / GRID_COUNT
		local sx = ORIGIN_X + xDx * AXIS_LEN * frac
		local sy = ORIGIN_Y + xDy * AXIS_LEN * frac
		makeLine(sx, sy, AXIS_LEN, -90, 1, gridColor, 0.6)

		sx = ORIGIN_X + yDx * AXIS_LEN * frac
		sy = ORIGIN_Y + yDy * AXIS_LEN * frac
		makeLine(sx, sy, AXIS_LEN, 30, 1, gridColor, 0.6)
	end

	-- Side wall grid (YZ plane)
	for i = 0, GRID_COUNT do
		local frac = i / GRID_COUNT
		local sx = ORIGIN_X + zDx * AXIS_LEN * frac
		local sy = ORIGIN_Y + zDy * AXIS_LEN * frac
		makeLine(sx, sy, AXIS_LEN, -90, 1, gridColor, 0.65)

		sx = ORIGIN_X + yDx * AXIS_LEN * frac
		sy = ORIGIN_Y + yDy * AXIS_LEN * frac
		makeLine(sx, sy, AXIS_LEN, 150, 1, gridColor, 0.65)
	end

	-- Colored axis lines (on top of grid)
	for _, info in ipairs(axisInfo) do
		makeLine(ORIGIN_X, ORIGIN_Y, AXIS_LEN, info.angle, 2, info.color, 0.25)
	end

	-- Origin dot
	local originDot = Instance.new("Frame")
	originDot.Size = UDim2.new(0, 6, 0, 6)
	originDot.AnchorPoint = Vector2.new(0.5, 0.5)
	originDot.Position = UDim2.new(0, ORIGIN_X, 0, ORIGIN_Y)
	originDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	originDot.BorderSizePixel = 0
	originDot.ZIndex = 5
	originDot.Parent = container
	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(1, 0)
	dotCorner.Parent = originDot

	-- Build force lines, axis labels, and value readouts for each axis
	local result = {}

	for i, info in ipairs(axisInfo) do
		local dx, dy = dirVec(info.angle)

		-- Axis label at the tip of the axis
		local labelX = ORIGIN_X + dx * (AXIS_LEN + 12)
		local labelY = ORIGIN_Y + dy * (AXIS_LEN + 12)
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(0, 16, 0, 16)
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.new(0, labelX, 0, labelY)
		label.BackgroundTransparency = 1
		label.Text = info.name
		label.TextColor3 = info.color
		label.Font = Enum.Font.GothamBold
		label.TextSize = 11
		label.ZIndex = 5
		label.Parent = container

		-- Force line: grows from origin along this axis
		-- AnchorPoint (0, 0.5) means the left edge sits at the origin
		-- Rotation points it along the axis direction
		-- Growing Size.X.Offset extends it outward from origin
		local forceLine = Instance.new("Frame")
		forceLine.AnchorPoint = Vector2.new(0, 0.5)
		forceLine.Position = UDim2.new(0, ORIGIN_X, 0, ORIGIN_Y)
		forceLine.Size = UDim2.new(0, 0, 0, 6)
		forceLine.Rotation = info.angle
		forceLine.BackgroundColor3 = info.color
		forceLine.BackgroundTransparency = 0
		forceLine.BorderSizePixel = 0
		forceLine.ZIndex = 4
		forceLine.Parent = container

		local lineCorner = Instance.new("UICorner")
		lineCorner.CornerRadius = UDim.new(0, 3)
		lineCorner.Parent = forceLine

		-- Value readout below the graph
		local readoutX = (i - 1) * 60 + 6
		local readoutY = SIZE + 4

		local colorDot = Instance.new("Frame")
		colorDot.Size = UDim2.new(0, 8, 0, 8)
		colorDot.Position = UDim2.new(0, readoutX, 0, readoutY + 6)
		colorDot.BackgroundColor3 = info.color
		colorDot.BorderSizePixel = 0
		colorDot.Parent = container
		local cdCorner = Instance.new("UICorner")
		cdCorner.CornerRadius = UDim.new(1, 0)
		cdCorner.Parent = colorDot

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(0, 50, 0, 14)
		nameLabel.Position = UDim2.new(0, readoutX + 12, 0, readoutY + 2)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = info.name .. ":"
		nameLabel.TextColor3 = info.color
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.TextSize = 10
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.Parent = container

		local valueLabel = Instance.new("TextLabel")
		valueLabel.Name = info.name .. "Value"
		valueLabel.Size = UDim2.new(0, 54, 0, 14)
		valueLabel.Position = UDim2.new(0, readoutX, 0, readoutY + 18)
		valueLabel.BackgroundTransparency = 1
		valueLabel.Text = "0.0"
		valueLabel.TextColor3 = Color3.fromRGB(140, 142, 165)
		valueLabel.Font = Enum.Font.Gotham
		valueLabel.TextSize = 10
		valueLabel.TextXAlignment = Enum.TextXAlignment.Left
		valueLabel.Parent = container

		result[info.name] = {
			forceLine = forceLine,
			baseAngle = info.angle,
			maxLength = AXIS_LEN,
			value = valueLabel,
		}
	end

	return result
end

return uiCreation
