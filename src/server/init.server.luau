-- Services
local playerService = game:GetService("Players")
local runService = game:GetService("RunService")
local serverScriptService = game:GetService("ServerScriptService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

-- Modules
local profileStore = require(replicatedStorage.Shared.ProfileStore)
local template =  require(replicatedStorage.Shared.template)
local dataManager = require(replicatedStorage.Shared.dataManager)

-- Events
-- local updateGoldEvent = replicatedStorage.updateGoldEvent -- Example of an event

-- Used to have two different data sets of live data and data on roblox studio
local function getStoreName()
	return runService:IsStudio() and "Test" or "Live"
end

-- Access Profile Store
local playerStore = profileStore.New(getStoreName(), template)

-- Add leaderstats and synchronize player data
function initialize(player: Player, profile: typeof(playerStore:StartSessionAsync()))
	
	-- leaderstats
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local level = Instance.new("IntValue")
	level.Name = "level"
	level.Value = 1 --profile.Data.level
	level.Parent = leaderstats

	-- Sync player data such as ui
	--updateGoldEvent:FireClient(player, profile.Data.gold)
	
end

function playerAdded(player: Player)
	-- Start a new profile session, this is the key
	local profile = playerStore:StartSessionAsync("Player " .. player.UserId, {
		cancel = function()
			return player.Parent ~= playerService
		end,
	})

	-- Sanity Check to ensure profile exists
	if profile ~= nil then

		profile:AddUserId(player.UserId) -- GDPR Compliance
		profile:Reconcile() -- Fill in missing data variables from template, template can change and be added and this will figure it out

		-- Happens when player leaves or Joins a new server, aka session locking
		profile.OnSessionEnd:Connect(function()
			dataManager.Profiles[player] = nil
			player:Kick("Data Error. Please Rejoin the Game")
		end)

		if player.Parent == playerService then
			-- Access the Data by accessing the data manager
			dataManager.Profiles[player] = profile
			initialize(player, profile)
		else
			profile:EndSession()
		end

	else
		-- Server Shuts Down while player is joining
		player:Kick("Data Error. Please Rejoin the Game")
	end
end

-- Helper function to turn the player into a ball when they load in
local function turnPlayerIntoBall(player, character)
	-- Wait for humanoid and hrp to load
	local humanoid = character:WaitForChild("Humanoid")
	local hrp = character:WaitForChild("HumanoidRootPart")

	-- Remove normal movement abilities for the player
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0

	-- Stop the Humanoid from fighting with our BodyGyro for rotation control
	humanoid.AutoRotate = false

	-- Prevent player from dying when the head is deleted
	humanoid.RequiresNeck = false

	-- Ensure the HumanoidRootPart stays invisible
	hrp.Transparency = 1

	-- Loop through the character and remove everything except the HRP and Humanoid
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" then
			--child:Destroy()
			-- Temporary Change so that I can see the Humanoid
			child.Massless = true
			child.CanCollide = false
		elseif child:IsA("Accessory") or child:IsA("Clothing") or child:IsA("CharacterMesh") or child:IsA("ShirtGraphic") or child:IsA("FaceControls") then
			child:Destroy()
		end
	end

	-- Grab the playerBall from replicatedStorage
	local ballPart = replicatedStorage:FindFirstChild("playerBall")

	-- Lower the character so the ball sits on the ground
	local ballRadius = ballPart.Size.Y / 2
	humanoid.HipHeight = ballRadius - (hrp.Size.Y / 2)

	if ballPart then
		local playerBall = ballPart:Clone()
		playerBall.Parent = character
		playerBall.CFrame = hrp.CFrame
		playerBall.Massless = true
		playerBall.CanCollide = false

		-- Rigid weld, zero lag
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hrp
		weld.Part1 = playerBall
		weld.Parent = playerBall
	else
		warn("Could not find 'playerBall' in ReplicatedStorage")
	end

	-- Handle removing any player accessories after humanoid is dropped in
	character.ChildAdded:Connect(function(child)
		if child:IsA("Accessory") or child:IsA("Clothing") or child:IsA("CharacterMesh") or child:IsA("ShirtGraphic") then
			child:Destroy()
		elseif child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" and child.Name ~= "playerBall" then
			child:Destroy()
		end
	end)
end

-- AI Help RemoteFunction
local SERVER_URL = "https://s26-cse-334-1.onrender.com"

local getAIHelp = Instance.new("RemoteFunction")
getAIHelp.Name = "GetAIHelp"
getAIHelp.Parent = replicatedStorage

getAIHelp.OnServerInvoke = function(_player, levelId, promptId)
	local url = SERVER_URL .. "/api/aiHelper/" .. tostring(levelId) .. "/" .. tostring(promptId)
	local success, result = pcall(function()
		return HttpService:GetAsync(url)
	end)
	if not success then
		return "Error: Could not reach the AI server. Make sure the server is running."
	end
	local decoded = HttpService:JSONDecode(result)
	return decoded.response or "Error: Unexpected response from server."
end

-- General Server Setup
playerService.PlayerAdded:Connect(function(player)
	playerAdded(player) -- Creates and Stores Profile
	player.CharacterAdded:Connect(function(character)
		-- Once The Character has been created go ahead and turn them into a ball
		turnPlayerIntoBall(player, character)
	end)
end)

-- Early Joiners, more so a studio thing
for _, player in playerService:GetPlayers() do
	task.spawn(playerAdded, player)
end

-- For players leaving
playerService.PlayerRemoving:Connect(function(player)
	local profile = dataManager.Profiles[player]
	if not profile then return end
	profile:EndSession()
	dataManager.Profiles[player] = nil
end)