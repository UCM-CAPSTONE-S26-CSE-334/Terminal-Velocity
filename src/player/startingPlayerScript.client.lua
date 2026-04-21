local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local PlayerModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
local camera = workspace.CurrentCamera

-- Modules
local Shared = ReplicatedStorage:WaitForChild("Shared")
local uiCreation = require(Shared:WaitForChild("uiCreation"))
local gyroscope = require(Shared:WaitForChild("gyroscope"))
local sliderInput = require(Shared:WaitForChild("sliderInput"))
local ballMovement = require(Shared:WaitForChild("ballMovement"))
local levelData = require(Shared:WaitForChild("levelData"))
local levelUiDisplay = require(Shared:WaitForChild("levelUiDisplay"))

-- Grab UI elements that I made manually
local playScreenGui = playerGui:WaitForChild("playScreenGui")
local playScreenFrame = playScreenGui:WaitForChild("playScreenFrame")
local totalProgressFrame = playScreenFrame:WaitForChild("totalProgressFrame")
local currentProgressFrame = playScreenFrame:WaitForChild("currentProgressFrame")
local playButton = playScreenFrame:WaitForChild("playButton")
local gameLoadProgressText = playScreenFrame:WaitForChild("gameLoadProgressText")
local gameTitleText = playScreenFrame:WaitForChild("gameTitleText")

-- Function Declarations
local displayPrompt
local beginLevel1
local beginLevel2
local beginLevel3
local teleportToLevel
local beginfreeplay

-- Creates and returns an AI Help overlay window (hidden by default)
local function createAIHelpWindow(levelId)
	local aiHelpGui = Instance.new("ScreenGui")
	aiHelpGui.Name = "AIHelpGui"
	aiHelpGui.ResetOnSpawn = false
	aiHelpGui.IgnoreGuiInset = true
	aiHelpGui.DisplayOrder = 30
	aiHelpGui.Enabled = false
	aiHelpGui.Parent = playerGui

	local dimOverlay = Instance.new("Frame")
	dimOverlay.Size = UDim2.new(1, 0, 1, 0)
	dimOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	dimOverlay.BackgroundTransparency = 0.45
	dimOverlay.BorderSizePixel = 0
	dimOverlay.Parent = aiHelpGui

	local windowCard = Instance.new("Frame")
	windowCard.Name = "WindowCard"
	windowCard.AnchorPoint = Vector2.new(0.5, 0.5)
	windowCard.Position = UDim2.new(0.5, 0, 0.5, 0)
	windowCard.Size = UDim2.new(0.78, 0, 0.72, 0)
	windowCard.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
	windowCard.BackgroundTransparency = 0.05
	windowCard.BorderSizePixel = 0
	windowCard.Parent = aiHelpGui

	local windowCorner = Instance.new("UICorner")
	windowCorner.CornerRadius = UDim.new(0, 14)
	windowCorner.Parent = windowCard

	-- Title
	local titleLabel = Instance.new("TextLabel")
	titleLabel.AnchorPoint = Vector2.new(0.5, 0)
	titleLabel.Position = UDim2.new(0.5, 0, 0, 15)
	titleLabel.Size = UDim2.new(0.7, 0, 0, 36)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = "AI Help"
	titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 22
	titleLabel.Parent = windowCard

	-- Close (X) button
	local closeButton = Instance.new("TextButton")
	closeButton.AnchorPoint = Vector2.new(1, 0)
	closeButton.Position = UDim2.new(1, -12, 0, 12)
	closeButton.Size = UDim2.new(0, 36, 0, 36)
	closeButton.BackgroundColor3 = Color3.fromRGB(200, 55, 55)
	closeButton.BorderSizePixel = 0
	closeButton.Text = "✕"
	closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeButton.Font = Enum.Font.GothamBold
	closeButton.TextSize = 18
	closeButton.Parent = windowCard

	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 8)
	closeCorner.Parent = closeButton

	-- Scrollable AI response area
	local scrollFrame = Instance.new("ScrollingFrame")
	scrollFrame.AnchorPoint = Vector2.new(0.5, 0)
	scrollFrame.Position = UDim2.new(0.5, 0, 0, 62)
	scrollFrame.Size = UDim2.new(0.9, 0, 1, -130)
	scrollFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
	scrollFrame.BorderSizePixel = 0
	scrollFrame.ScrollBarThickness = 6
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollFrame.Parent = windowCard

	local scrollCorner = Instance.new("UICorner")
	scrollCorner.CornerRadius = UDim.new(0, 8)
	scrollCorner.Parent = scrollFrame

	local scrollPadding = Instance.new("UIPadding")
	scrollPadding.PaddingLeft = UDim.new(0, 12)
	scrollPadding.PaddingRight = UDim.new(0, 12)
	scrollPadding.PaddingTop = UDim.new(0, 10)
	scrollPadding.PaddingBottom = UDim.new(0, 10)
	scrollPadding.Parent = scrollFrame

	local responseLabel = Instance.new("TextLabel")
	responseLabel.Size = UDim2.new(1, 0, 0, 0)
	responseLabel.AutomaticSize = Enum.AutomaticSize.Y
	responseLabel.BackgroundTransparency = 1
	responseLabel.Text = "Press a button below to get help."
	responseLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
	responseLabel.Font = Enum.Font.Gotham
	responseLabel.TextSize = 15
	responseLabel.TextWrapped = true
	responseLabel.TextXAlignment = Enum.TextXAlignment.Left
	responseLabel.TextYAlignment = Enum.TextYAlignment.Top
	responseLabel.Parent = scrollFrame

	-- Bottom button row
	local buttonsContainer = Instance.new("Frame")
	buttonsContainer.AnchorPoint = Vector2.new(0.5, 1)
	buttonsContainer.Position = UDim2.new(0.5, 0, 1, -14)
	buttonsContainer.Size = UDim2.new(0.9, 0, 0, 44)
	buttonsContainer.BackgroundTransparency = 1
	buttonsContainer.Parent = windowCard

	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Horizontal
	listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	listLayout.Padding = UDim.new(0, 10)
	listLayout.Parent = buttonsContainer

	local function makeButton(text, color, width)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0, width, 1, 0)
		btn.BackgroundColor3 = color
		btn.BorderSizePixel = 0
		btn.Text = text
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 14
		btn.AutoButtonColor = true
		btn.Parent = buttonsContainer

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = btn

		return btn
	end

	local hintsButton = makeButton("Get Hints", Color3.fromRGB(0, 130, 230), 130)
	local solutionButton = makeButton("Get Example Solution", Color3.fromRGB(30, 170, 90), 170)
	local clearButton = makeButton("Clear Text", Color3.fromRGB(90, 90, 95), 115)

	-- Wire up buttons
	local aiHelpRemote = ReplicatedStorage:WaitForChild("GetAIHelp")

	local function setLoading()
		responseLabel.Text = "Loading response..."
		responseLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
	end

	local function handleAIRequest(promptId)
		setLoading()
		task.spawn(function()
			local ok, result = pcall(function()
				return aiHelpRemote:InvokeServer(levelId, promptId)
			end)
			if ok and result then
				responseLabel.Text = result
				responseLabel.TextColor3 = Color3.fromRGB(210, 210, 210)
			else
				responseLabel.Text = "Error: Could not reach the AI server."
				responseLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
			end
		end)
	end

	hintsButton.MouseButton1Click:Connect(function()
		handleAIRequest(0)
	end)

	solutionButton.MouseButton1Click:Connect(function()
		handleAIRequest(1)
	end)

	clearButton.MouseButton1Click:Connect(function()
		responseLabel.Text = "Press a button below to get help."
		responseLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
	end)

	closeButton.MouseButton1Click:Connect(function()
		aiHelpGui.Enabled = false
	end)

	return {
		setVisible = function(visible)
			aiHelpGui.Enabled = visible
		end,
		destroy = function()
			aiHelpGui:Destroy()
		end,
	}
end

-- Turn off player movement (specifically mobile)
PlayerModule:GetControls():Disable()
playScreenGui.Enabled = true

-- ASSET PRELOADING
local assets = game:GetDescendants()
local totalAssets = #assets
local loadedAssets = 0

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

gameLoadProgressText.Visible = false
currentProgressFrame.Visible = false
totalProgressFrame.Visible = false
playButton.Visible = true

-- Constants
local ANSWER_TOLERANCE = 0.3

-- Teleport the player to the passed in level
teleportToLevel = function(lvl)
	local LevelsFolder = game:WaitForChild("Workspace"):WaitForChild("Levels")
	local levelModel = LevelsFolder:FindFirstChild(tostring(lvl))
	local spawnPart
	if levelModel then
		spawnPart = levelModel:FindFirstChild("spawn")
	else
		print("Level Model not Found")
		return
	end
	if not spawnPart then
		print("Level Spawn Part Not Found")
		return
	end

	local character = player.Character or player.CharacterAdded:Wait()
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.CFrame = spawnPart.CFrame + Vector3.new(0, 3, 0)

		local look = hrp.CFrame.LookVector
		local facingDir = Vector3.new(look.X, 0, look.Z).Unit

		local bodyGyro = hrp:FindFirstChild("OrientationLock")
		if not bodyGyro then
			bodyGyro = Instance.new("BodyGyro")
			bodyGyro.Name = "OrientationLock"
			bodyGyro.MaxTorque = Vector3.new(0, 50000, 0)
			bodyGyro.P = 10000
			bodyGyro.D = 500
			bodyGyro.Parent = hrp
		end
		bodyGyro.CFrame = CFrame.new(Vector3.zero, facingDir)

		-- Snap camera to new position
		if _G.resetCamera then
			_G.resetCamera()
		end
	end
end

displayPrompt = function(level)
	local levelData = levelData[level]
	local prompt

	teleportToLevel(level)

	prompt = levelUiDisplay.createLevelPrompt(playerGui, levelData, function(answer)
		if math.abs(answer - levelData.correctAnswer) <= ANSWER_TOLERANCE then
			prompt.showFeedback("Correct!", Color3.fromRGB(80, 255, 80))
			task.delay(1.5, function()
				prompt.destroy()
				if level == 1 then
					beginLevel1()
				elseif level == 2 then
					beginLevel2()
				elseif level == 3 then
					beginLevel3()
				end
			end)
		else
			prompt.showFeedback("Incorrect, try again!", Color3.fromRGB(255, 80, 80))
		end
	end)

	-- Add AI Help button for physics levels (skip freeplay level 3)
	if level ~= 3 then
		local aiWindow = createAIHelpWindow(level)

		local aiHelpButton = Instance.new("TextButton")
		aiHelpButton.Name = "AIHelpButton"
		aiHelpButton.AnchorPoint = Vector2.new(1, 0)
		aiHelpButton.Position = UDim2.new(1, -10, 0, 10)
		aiHelpButton.Size = UDim2.new(0, 130, 0, 32)
		aiHelpButton.BackgroundColor3 = Color3.fromRGB(120, 55, 210)
		aiHelpButton.BorderSizePixel = 0
		aiHelpButton.Text = "Get AI Help"
		aiHelpButton.TextColor3 = Color3.fromRGB(255, 255, 255)
		aiHelpButton.Font = Enum.Font.GothamBold
		aiHelpButton.TextSize = 14
		aiHelpButton.AutoButtonColor = true
		aiHelpButton.ZIndex = 3
		aiHelpButton.Parent = prompt.card

		local aiHelpCorner = Instance.new("UICorner")
		aiHelpCorner.CornerRadius = UDim.new(0, 8)
		aiHelpCorner.Parent = aiHelpButton

		aiHelpButton.MouseButton1Click:Connect(function()
			aiWindow.setVisible(true)
		end)

		-- Clean up the AI window when the prompt is destroyed
		local originalDestroy = prompt.destroy
		prompt.destroy = function()
			aiWindow.destroy()
			originalDestroy()
		end
	end
end

beginfreeplay = function()
	local slider = uiCreation.createSpeedSlider(playerGui)
	local velocityLabel, accelLabel = uiCreation.createVelAccelDisplay(playerGui)
	local calibrateButton = uiCreation.createZeroGyroscopeButton(playerGui)
	local forceAxes = uiCreation.createForceVisualizer(playerGui)

	gyroscope.init()
	gyroscope.calibrate()
	sliderInput.init(slider)

	calibrateButton.MouseButton1Click:Connect(function()
		gyroscope.calibrate()

		calibrateButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
		calibrateButton.Text = "Calibrated!"
		task.delay(0.5, function()
			calibrateButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
			calibrateButton.Text = "Zero Gyro"
		end)
	end)

	local function onCharacter(character)
		ballMovement.setup(character, gyroscope, sliderInput, velocityLabel, accelLabel, forceAxes)
	end

	if player.Character then
		onCharacter(player.Character)
	end
	player.CharacterAdded:Connect(onCharacter)
end

beginLevel1 = function()
	print("Level 1 Starting")

	local INITIAL_VELOCITY = 20
	local ACCELERATION = 5
	local TARGET_DISTANCE = 200

	local character = player.Character or player.CharacterAdded:Wait()
	local hrp = character:WaitForChild("HumanoidRootPart")

	local look = hrp.CFrame.LookVector
	local facingDir = Vector3.new(look.X, 0, look.Z).Unit

	local bodyVel = Instance.new("BodyVelocity")
	bodyVel.MaxForce = Vector3.new(10000, 0, 10000)
	bodyVel.Velocity = facingDir * INITIAL_VELOCITY
	bodyVel.P = 1250
	bodyVel.Parent = hrp

	local bodyGyro = hrp:FindFirstChild("OrientationLock")
	if bodyGyro then
		bodyGyro.CFrame = CFrame.new(Vector3.zero, facingDir)
	end

	-- UI
	local velocityLabel, accelLabel = uiCreation.createVelAccelDisplay(playerGui)
	local forceAxes = uiCreation.createForceVisualizer(playerGui)

	velocityLabel.AnchorPoint = Vector2.new(0, 1)
	velocityLabel.Position = UDim2.new(0, 20, 1, -60)

	accelLabel.AnchorPoint = Vector2.new(0, 1)
	accelLabel.Position = UDim2.new(0, 20, 1, -20)

	-- Time display
	local timeGui = Instance.new("ScreenGui")
	timeGui.Name = "TimeGui"
	timeGui.ResetOnSpawn = false
	timeGui.IgnoreGuiInset = true
	timeGui.DisplayOrder = 10
	timeGui.Parent = playerGui

	local timeLabel = Instance.new("TextLabel")
	timeLabel.Name = "TimeDisplay"
	timeLabel.AnchorPoint = Vector2.new(0, 1)
	timeLabel.Position = UDim2.new(0, 20, 1, -105)
	timeLabel.Size = UDim2.new(0, 200, 0, 30)
	timeLabel.BackgroundTransparency = 0.5
	timeLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	timeLabel.TextColor3 = Color3.fromRGB(255, 220, 100)
	timeLabel.Font = Enum.Font.GothamBold
	timeLabel.TextSize = 18
	timeLabel.Text = "t = 0.0s"
	timeLabel.Parent = timeGui

	local timeCorner = Instance.new("UICorner")
	timeCorner.CornerRadius = UDim.new(0, 8)
	timeCorner.Parent = timeLabel

	-- Simulation state
	local elapsed = 0
	local FORCE_VIS_MAX = 5

	local function updateForceAxis(axisData, normalized, displayValue)
		local length = math.abs(normalized) * axisData.maxLength
		if normalized >= 0 then
			axisData.forceLine.Rotation = axisData.baseAngle
		else
			axisData.forceLine.Rotation = axisData.baseAngle + 180
		end
		axisData.forceLine.Size = UDim2.new(0, length, 0, 6)
		axisData.value.Text = string.format("%.1f", displayValue)
	end

	local simConnection
	simConnection = RunService.Heartbeat:Connect(function(dt)
		if not hrp or not hrp.Parent then
			simConnection:Disconnect()
			return
		end

		elapsed += dt
		local currentSpeed = INITIAL_VELOCITY + (ACCELERATION * elapsed)
		local totalDistance = (INITIAL_VELOCITY * elapsed) + (0.5 * ACCELERATION * elapsed * elapsed)

		bodyVel.Velocity = facingDir * currentSpeed

		-- UI
		timeLabel.Text = string.format("t = %.1fs", elapsed)
		velocityLabel.Text = string.format("%.1f studs/s", currentSpeed)
		accelLabel.Text = string.format("%.1f studs/s²", ACCELERATION)

		-- Force visualizer
		local forceX = facingDir.X * ACCELERATION
		local forceZ = facingDir.Z * ACCELERATION
		local gravityForce = -workspace.Gravity

		updateForceAxis(forceAxes.X, math.clamp(forceX / FORCE_VIS_MAX, -1, 1), forceX)
		updateForceAxis(forceAxes.Y, math.clamp(gravityForce / FORCE_VIS_MAX, -1, 1), gravityForce)
		updateForceAxis(forceAxes.Z, math.clamp(forceZ / FORCE_VIS_MAX, -1, 1), forceZ)

		-- Distance check
		if totalDistance >= TARGET_DISTANCE then
			simConnection:Disconnect()
			bodyVel.Velocity = Vector3.zero
			timeLabel.Text = string.format("t = %.2fs — 200 studs reached!", elapsed)

			-- Clean up level 1 UI
			local velAccelGui = playerGui:FindFirstChild("VelAccelGui")
			if velAccelGui then velAccelGui:Destroy() end

			local forceGui = playerGui:FindFirstChild("ForceVisualizerGui")
			if forceGui then forceGui:Destroy() end

			timeGui:Destroy()

			-- Show completion UI
			local completeGui = Instance.new("ScreenGui")
			completeGui.Name = "LevelCompleteGui"
			completeGui.ResetOnSpawn = false
			completeGui.IgnoreGuiInset = true
			completeGui.DisplayOrder = 20
			completeGui.Parent = playerGui

			local frame = Instance.new("Frame")
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.Position = UDim2.new(0.5, 0, 0.5, 0)
			frame.Size = UDim2.new(0, 320, 0, 180)
			frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
			frame.BackgroundTransparency = 0.1
			frame.BorderSizePixel = 0
			frame.Parent = completeGui

			local frameCorner = Instance.new("UICorner")
			frameCorner.CornerRadius = UDim.new(0, 12)
			frameCorner.Parent = frame

			local messageLabel = Instance.new("TextLabel")
			messageLabel.AnchorPoint = Vector2.new(0.5, 0)
			messageLabel.Position = UDim2.new(0.5, 0, 0, 20)
			messageLabel.Size = UDim2.new(0.9, 0, 0, 80)
			messageLabel.BackgroundTransparency = 1
			messageLabel.Text = string.format("Level 1 Complete!\nYou traveled 200 studs in %.2fs", elapsed)
			messageLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			messageLabel.Font = Enum.Font.GothamBold
			messageLabel.TextSize = 18
			messageLabel.TextWrapped = true
			messageLabel.Parent = frame

			local continueButton = Instance.new("TextButton")
			continueButton.AnchorPoint = Vector2.new(0.5, 1)
			continueButton.Position = UDim2.new(0.5, 0, 1, -20)
			continueButton.Size = UDim2.new(0, 200, 0, 45)
			continueButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
			continueButton.Text = "Continue"
			continueButton.TextColor3 = Color3.fromRGB(255, 255, 255)
			continueButton.Font = Enum.Font.GothamBold
			continueButton.TextSize = 20
			continueButton.BorderSizePixel = 0
			continueButton.Parent = frame

			local btnCorner = Instance.new("UICorner")
			btnCorner.CornerRadius = UDim.new(0, 8)
			btnCorner.Parent = continueButton

			continueButton.MouseButton1Click:Connect(function()
				completeGui:Destroy()
				bodyVel:Destroy()
				displayPrompt(2)
			end)
		end
	end)
end

beginLevel2 = function()
	print("Level 2 Starting")

	local HORIZONTAL_SPEED = 50
	local CLIFF_HEIGHT = 100
	local CUSTOM_GRAVITY = 70

	workspace.Gravity = CUSTOM_GRAVITY

	local character = player.Character or player.CharacterAdded:Wait()
	local hrp = character:WaitForChild("HumanoidRootPart")

	local look = hrp.CFrame.LookVector
	local facingDir = Vector3.new(look.X, 0, look.Z).Unit

	local bodyVel = Instance.new("BodyVelocity")
	bodyVel.MaxForce = Vector3.new(10000, 0, 10000)
	bodyVel.Velocity = facingDir * HORIZONTAL_SPEED
	bodyVel.P = 10000
	bodyVel.Parent = hrp

	local bodyGyro = hrp:FindFirstChild("OrientationLock")
	if bodyGyro then
		bodyGyro.CFrame = CFrame.new(Vector3.zero, facingDir)
	end

	-- UI
	local forceAxes = uiCreation.createForceVisualizer(playerGui)

	local statsGui = Instance.new("ScreenGui")
	statsGui.Name = "Level2StatsGui"
	statsGui.ResetOnSpawn = false
	statsGui.IgnoreGuiInset = true
	statsGui.DisplayOrder = 10
	statsGui.Parent = playerGui

	local heightLabel = Instance.new("TextLabel")
	heightLabel.AnchorPoint = Vector2.new(0, 1)
	heightLabel.Position = UDim2.new(0, 20, 1, -60)
	heightLabel.Size = UDim2.new(0, 220, 0, 35)
	heightLabel.BackgroundTransparency = 0.5
	heightLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	heightLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	heightLabel.Font = Enum.Font.GothamBold
	heightLabel.TextSize = 18
	heightLabel.Text = "Height: " .. tostring(CLIFF_HEIGHT) .. " studs"
	heightLabel.Parent = statsGui

	local heightCorner = Instance.new("UICorner")
	heightCorner.CornerRadius = UDim.new(0, 8)
	heightCorner.Parent = heightLabel

	local distanceLabel = Instance.new("TextLabel")
	distanceLabel.AnchorPoint = Vector2.new(0, 1)
	distanceLabel.Position = UDim2.new(0, 20, 1, -105)
	distanceLabel.Size = UDim2.new(0, 220, 0, 35)
	distanceLabel.BackgroundTransparency = 0.5
	distanceLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	distanceLabel.TextColor3 = Color3.fromRGB(255, 220, 100)
	distanceLabel.Font = Enum.Font.GothamBold
	distanceLabel.TextSize = 18
	distanceLabel.Text = "Distance: 0.0 studs"
	distanceLabel.Parent = statsGui

	local distanceCorner = Instance.new("UICorner")
	distanceCorner.CornerRadius = UDim.new(0, 8)
	distanceCorner.Parent = distanceLabel

	-- Simulation state
	local startY = hrp.Position.Y
	local groundY = startY - CLIFF_HEIGHT
	local isFalling = false
	local fallingStartPos = nil
	local horizontalDistance = 0
	local FORCE_VIS_MAX = 5

	local function updateForceAxis(axisData, normalized, displayValue)
		local length = math.abs(normalized) * axisData.maxLength
		if normalized >= 0 then
			axisData.forceLine.Rotation = axisData.baseAngle
		else
			axisData.forceLine.Rotation = axisData.baseAngle + 180
		end
		axisData.forceLine.Size = UDim2.new(0, length, 0, 6)
		axisData.value.Text = string.format("%.1f", displayValue)
	end

	local simConnection
	simConnection = RunService.Heartbeat:Connect(function(dt)
		if not hrp or not hrp.Parent then
			simConnection:Disconnect()
			return
		end

		local currentY = hrp.Position.Y
		local heightAboveGround = math.max(0, currentY - groundY)

		if not isFalling and (startY - currentY) > 0.25 then
			isFalling = true
			fallingStartPos = hrp.Position
		end

		if isFalling then
			local delta = hrp.Position - fallingStartPos
			horizontalDistance = math.abs(delta.X * facingDir.X + delta.Z * facingDir.Z)
			distanceLabel.Text = string.format("Distance: %.1f studs", horizontalDistance)
		end

		heightLabel.Text = string.format("Height: %.1f studs", heightAboveGround)

		-- Force visualizer
		local forceX = facingDir.X * 0
		local forceZ = facingDir.Z * 0
		local gravityForce = -CUSTOM_GRAVITY

		updateForceAxis(forceAxes.X, math.clamp(forceX / FORCE_VIS_MAX, -1, 1), forceX)
		updateForceAxis(forceAxes.Y, math.clamp(gravityForce / FORCE_VIS_MAX, -1, 1), gravityForce)
		updateForceAxis(forceAxes.Z, math.clamp(forceZ / FORCE_VIS_MAX, -1, 1), forceZ)

		-- Hit the ground
		if isFalling and heightAboveGround <= 0 then
			simConnection:Disconnect()
			bodyVel.Velocity = Vector3.zero

			heightLabel.Text = "Height: 0.0 studs"
			distanceLabel.Text = string.format("Distance: %.1f studs", horizontalDistance)

			-- Clean up UI
			local forceGui = playerGui:FindFirstChild("ForceVisualizerGui")
			if forceGui then forceGui:Destroy() end
			statsGui:Destroy()

			-- Completion UI
			local completeGui = Instance.new("ScreenGui")
			completeGui.Name = "LevelCompleteGui"
			completeGui.ResetOnSpawn = false
			completeGui.IgnoreGuiInset = true
			completeGui.DisplayOrder = 20
			completeGui.Parent = playerGui

			local frame = Instance.new("Frame")
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.Position = UDim2.new(0.5, 0, 0.5, 0)
			frame.Size = UDim2.new(0, 320, 0, 180)
			frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
			frame.BackgroundTransparency = 0.1
			frame.BorderSizePixel = 0
			frame.Parent = completeGui

			local frameCorner = Instance.new("UICorner")
			frameCorner.CornerRadius = UDim.new(0, 12)
			frameCorner.Parent = frame

			local messageLabel = Instance.new("TextLabel")
			messageLabel.AnchorPoint = Vector2.new(0.5, 0)
			messageLabel.Position = UDim2.new(0.5, 0, 0, 20)
			messageLabel.Size = UDim2.new(0.9, 0, 0, 80)
			messageLabel.BackgroundTransparency = 1
			messageLabel.Text = string.format("Level 2 Complete!\nYou traveled %.1f studs horizontally!", horizontalDistance)
			messageLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			messageLabel.Font = Enum.Font.GothamBold
			messageLabel.TextSize = 18
			messageLabel.TextWrapped = true
			messageLabel.Parent = frame

			local continueButton = Instance.new("TextButton")
			continueButton.AnchorPoint = Vector2.new(0.5, 1)
			continueButton.Position = UDim2.new(0.5, 0, 1, -20)
			continueButton.Size = UDim2.new(0, 200, 0, 45)
			continueButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
			continueButton.Text = "Continue"
			continueButton.TextColor3 = Color3.fromRGB(255, 255, 255)
			continueButton.Font = Enum.Font.GothamBold
			continueButton.TextSize = 20
			continueButton.BorderSizePixel = 0
			continueButton.Parent = frame

			local btnCorner = Instance.new("UICorner")
			btnCorner.CornerRadius = UDim.new(0, 8)
			btnCorner.Parent = continueButton

			continueButton.MouseButton1Click:Connect(function()
				completeGui:Destroy()
				bodyVel:Destroy()
				displayPrompt(3)
			end)
		end
	end)
end

beginLevel3 = function()
	print("Level 3 Starting")

	-- Remove the orientation lock so ballMovement's BodyGyro takes over
	local character = player.Character
	if character then
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if hrp then
			local lock = hrp:FindFirstChild("OrientationLock")
			if lock then lock:Destroy() end
		end
	end

	if _G.resetCamera then
		_G.resetCamera()
	end
	beginfreeplay()
end

-- GAME START: show the level prompt first, game UI comes after
local function startGame()
	local level = player:WaitForChild("leaderstats"):WaitForChild("level").Value
	displayPrompt(level)
end

-- PLAY BUTTON (mobile + gyroscope gate)
playButton.MouseButton1Click:Connect(function()
	local isMobile = UserInputService.TouchEnabled
		and not UserInputService.KeyboardEnabled
		and not UserInputService.GamepadEnabled

	playScreenGui.Enabled = false
	startGame()

	--[[if not isMobile then
		gameLoadProgressText.Visible = true
		gameLoadProgressText.Text = "This game is only playable on mobile devices!"
		playButton.Visible = false
	elseif not gyroscope.isSupported() then
		gameLoadProgressText.Visible = true
		gameLoadProgressText.Text = "A gyroscope is required to play this game!"
		playButton.Visible = false
	else
		playScreenGui.Enabled = false
		startGame()
	end--]]
end)