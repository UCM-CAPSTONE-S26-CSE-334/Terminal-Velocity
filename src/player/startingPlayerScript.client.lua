local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local PlayerModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))

-- Grab UI elements
local playScreenGui = playerGui:WaitForChild("playScreenGui")
local playScreenFrame = playScreenGui:WaitForChild("playScreenFrame")
local totalProgressFrame = playScreenFrame:WaitForChild("totalProgressFrame")
local currentProgressFrame = playScreenFrame:WaitForChild("currentProgressFrame")
local playButton = playScreenFrame:WaitForChild("playButton")
local gameLoadProgressText = playScreenFrame:WaitForChild("gameLoadProgressText")
local gameTitleText = playScreenFrame:WaitForChild("gameTitleText")

PlayerModule:GetControls():Disable()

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

-- Handle play button logic along with making sure player is playing on mobile
playButton.MouseButton1Click:Connect(function()
	local isMobile = UserInputService.TouchEnabled
		and not UserInputService.KeyboardEnabled
		and not UserInputService.GamepadEnabled

	if isMobile then
		playScreenGui.Enabled = false
	else
		gameLoadProgressText.Visible = true
		gameLoadProgressText.Text = "This game is only playable on mobile devices!"
		playButton.Visible = false
	end
end)