local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local PlayerModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))

-- Modules
local Shared = ReplicatedStorage:WaitForChild("Shared")
local uiCreation = require(Shared:WaitForChild("uiCreation"))
local gyroscope = require(Shared:WaitForChild("gyroscope"))
local sliderInput = require(Shared:WaitForChild("sliderInput"))
local ballMovement = require(Shared:WaitForChild("ballMovement"))

-- Grab UI elements that I made manually
local playScreenGui = playerGui:WaitForChild("playScreenGui")
local playScreenFrame = playScreenGui:WaitForChild("playScreenFrame")
local totalProgressFrame = playScreenFrame:WaitForChild("totalProgressFrame")
local currentProgressFrame = playScreenFrame:WaitForChild("currentProgressFrame")
local playButton = playScreenFrame:WaitForChild("playButton")
local gameLoadProgressText = playScreenFrame:WaitForChild("gameLoadProgressText")
local gameTitleText = playScreenFrame:WaitForChild("gameTitleText")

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

-- GAME START
local function startGame()
	-- Create all UI
	local slider = uiCreation.createSpeedSlider(playerGui)
	local velocityLabel, accelLabel = uiCreation.createVelAccelDisplay(playerGui)
	local calibrateButton = uiCreation.createZeroGyroscopeButton(playerGui)
    local forceAxes = uiCreation.createForceVisualizer(playerGui)

	-- Initialize modules
	gyroscope.init()
	gyroscope.calibrate()
	sliderInput.init(slider)

	-- Wire up calibrate button
	calibrateButton.MouseButton1Click:Connect(function()
		gyroscope.calibrate()

		calibrateButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
		calibrateButton.Text = "Calibrated!"
		task.delay(0.5, function()
			calibrateButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
			calibrateButton.Text = "Zero Gyro"
		end)
	end)

	-- Setup ball movement on current and future characters
	local function onCharacter(character)
		ballMovement.setup(character, gyroscope, sliderInput, velocityLabel, accelLabel, forceAxes)
	end

	if player.Character then
		onCharacter(player.Character)
	end
	player.CharacterAdded:Connect(onCharacter)
end

-- PLAY BUTTON (mobile + gyroscope gate)
playButton.MouseButton1Click:Connect(function()
	local isMobile = UserInputService.TouchEnabled
		and not UserInputService.KeyboardEnabled
		and not UserInputService.GamepadEnabled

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