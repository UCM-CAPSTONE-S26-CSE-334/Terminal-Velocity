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
local aiUiCreation = require(Shared:WaitForChild("aiUiCreation"))

-- Grab UI elements that I made manually
local playScreenGui = playerGui:WaitForChild("playScreenGui")
local playScreenFrame = playScreenGui:WaitForChild("playScreenFrame")
local totalProgressFrame = playScreenFrame:WaitForChild("totalProgressFrame")
local currentProgressFrame = playScreenFrame:WaitForChild("currentProgressFrame")
local playButton = playScreenFrame:WaitForChild("playButton")
local gameLoadProgressText = playScreenFrame:WaitForChild("gameLoadProgressText")

-- Function Declarations
local displayPrompt
local beginLevel1
local beginLevel2
local beginLevel3
local teleportToLevel
local beginfreeplay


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
		local aiWindow = aiUiCreation.createAIHelpWindow(playerGui, level)

		local aiHelpButton = Instance.new("TextButton")
		aiHelpButton.Name = "AIHelpButton"
		aiHelpButton.AnchorPoint = Vector2.new(1, 0)
		aiHelpButton.Position = UDim2.new(1, -10, 0, 10)
		aiHelpButton.Size = UDim2.new(0, 130, 0, 32)
		aiHelpButton.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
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
	timeLabel.BackgroundTransparency = 0.08
	timeLabel.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
	timeLabel.TextColor3 = Color3.fromRGB(245, 158, 11)
	timeLabel.Font = Enum.Font.GothamBold
	timeLabel.TextSize = 18
	timeLabel.Text = "t = 0.0s"
	timeLabel.Parent = timeGui

	local timeCorner = Instance.new("UICorner")
	timeCorner.CornerRadius = UDim.new(0, 8)
	timeCorner.Parent = timeLabel

	local timeStroke = Instance.new("UIStroke")
	timeStroke.Color = Color3.fromRGB(245, 158, 11)
	timeStroke.Thickness = 1
	timeStroke.Transparency = 0.55
	timeStroke.Parent = timeLabel

	local timePadding = Instance.new("UIPadding")
	timePadding.PaddingLeft = UDim.new(0, 10)
	timePadding.Parent = timeLabel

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
			frame.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
			frame.BackgroundTransparency = 0.04
			frame.BorderSizePixel = 0
			frame.Parent = completeGui

			local frameCorner = Instance.new("UICorner")
			frameCorner.CornerRadius = UDim.new(0, 12)
			frameCorner.Parent = frame

			local frameStroke = Instance.new("UIStroke")
			frameStroke.Color = Color3.fromRGB(255, 255, 255)
			frameStroke.Thickness = 1
			frameStroke.Transparency = 0.88
			frameStroke.Parent = frame

			local messageLabel = Instance.new("TextLabel")
			messageLabel.AnchorPoint = Vector2.new(0.5, 0)
			messageLabel.Position = UDim2.new(0.5, 0, 0, 20)
			messageLabel.Size = UDim2.new(0.9, 0, 0, 80)
			messageLabel.BackgroundTransparency = 1
			messageLabel.Text = string.format("Level 1 Complete!\nYou traveled 200 studs in %.2fs", elapsed)
			messageLabel.TextColor3 = Color3.fromRGB(235, 235, 245)
			messageLabel.Font = Enum.Font.GothamBold
			messageLabel.TextSize = 18
			messageLabel.TextWrapped = true
			messageLabel.Parent = frame

			local continueButton = Instance.new("TextButton")
			continueButton.AnchorPoint = Vector2.new(0.5, 1)
			continueButton.Position = UDim2.new(0.5, 0, 1, -20)
			continueButton.Size = UDim2.new(0, 200, 0, 45)
			continueButton.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
			continueButton.Text = "Continue"
			continueButton.TextColor3 = Color3.fromRGB(255, 255, 255)
			continueButton.Font = Enum.Font.GothamBold
			continueButton.TextSize = 20
			continueButton.BorderSizePixel = 0
			continueButton.AutoButtonColor = true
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
	heightLabel.BackgroundTransparency = 0.08
	heightLabel.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
	heightLabel.TextColor3 = Color3.fromRGB(235, 235, 245)
	heightLabel.Font = Enum.Font.GothamBold
	heightLabel.TextSize = 18
	heightLabel.Text = "Height: " .. tostring(CLIFF_HEIGHT) .. " studs"
	heightLabel.Parent = statsGui

	local heightCorner = Instance.new("UICorner")
	heightCorner.CornerRadius = UDim.new(0, 8)
	heightCorner.Parent = heightLabel

	local heightStroke = Instance.new("UIStroke")
	heightStroke.Color = Color3.fromRGB(245, 158, 11)
	heightStroke.Thickness = 1
	heightStroke.Transparency = 0.55
	heightStroke.Parent = heightLabel

	local heightPadding = Instance.new("UIPadding")
	heightPadding.PaddingLeft = UDim.new(0, 10)
	heightPadding.Parent = heightLabel

	local distanceLabel = Instance.new("TextLabel")
	distanceLabel.AnchorPoint = Vector2.new(0, 1)
	distanceLabel.Position = UDim2.new(0, 20, 1, -105)
	distanceLabel.Size = UDim2.new(0, 220, 0, 35)
	distanceLabel.BackgroundTransparency = 0.08
	distanceLabel.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
	distanceLabel.TextColor3 = Color3.fromRGB(245, 158, 11)
	distanceLabel.Font = Enum.Font.GothamBold
	distanceLabel.TextSize = 18
	distanceLabel.Text = "Distance: 0.0 studs"
	distanceLabel.Parent = statsGui

	local distanceCorner = Instance.new("UICorner")
	distanceCorner.CornerRadius = UDim.new(0, 8)
	distanceCorner.Parent = distanceLabel

	local distanceStroke = Instance.new("UIStroke")
	distanceStroke.Color = Color3.fromRGB(245, 158, 11)
	distanceStroke.Thickness = 1
	distanceStroke.Transparency = 0.55
	distanceStroke.Parent = distanceLabel

	local distancePadding = Instance.new("UIPadding")
	distancePadding.PaddingLeft = UDim.new(0, 10)
	distancePadding.Parent = distanceLabel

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
			frame.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
			frame.BackgroundTransparency = 0.04
			frame.BorderSizePixel = 0
			frame.Parent = completeGui

			local frameCorner = Instance.new("UICorner")
			frameCorner.CornerRadius = UDim.new(0, 12)
			frameCorner.Parent = frame

			local frameStroke = Instance.new("UIStroke")
			frameStroke.Color = Color3.fromRGB(255, 255, 255)
			frameStroke.Thickness = 1
			frameStroke.Transparency = 0.88
			frameStroke.Parent = frame

			local messageLabel = Instance.new("TextLabel")
			messageLabel.AnchorPoint = Vector2.new(0.5, 0)
			messageLabel.Position = UDim2.new(0.5, 0, 0, 20)
			messageLabel.Size = UDim2.new(0.9, 0, 0, 80)
			messageLabel.BackgroundTransparency = 1
			messageLabel.Text = string.format("Level 2 Complete!\nYou traveled %.1f studs horizontally!", horizontalDistance)
			messageLabel.TextColor3 = Color3.fromRGB(235, 235, 245)
			messageLabel.Font = Enum.Font.GothamBold
			messageLabel.TextSize = 18
			messageLabel.TextWrapped = true
			messageLabel.Parent = frame

			local continueButton = Instance.new("TextButton")
			continueButton.AnchorPoint = Vector2.new(0.5, 1)
			continueButton.Position = UDim2.new(0.5, 0, 1, -20)
			continueButton.Size = UDim2.new(0, 200, 0, 45)
			continueButton.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
			continueButton.Text = "Continue"
			continueButton.TextColor3 = Color3.fromRGB(255, 255, 255)
			continueButton.Font = Enum.Font.GothamBold
			continueButton.TextSize = 20
			continueButton.BorderSizePixel = 0
			continueButton.AutoButtonColor = true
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

	--playScreenGui.Enabled = false
	--startGame()

	if not isMobile then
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
	end
end)