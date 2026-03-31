-- Grab Game Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Helper function to turn the player into a ball when they load in
local function turnPlayerIntoBall(player, character)
    -- Wait for humanoid and hrp to load
	local humanoid = character:WaitForChild("Humanoid")
	local hrp = character:WaitForChild("HumanoidRootPart")

    -- Remove normal movement abilities for the player
    humanoid.JumpPower = 0
    humanoid.JumpHeight = 0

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

	-- Grab the playerBall from ReplicatedStorage
	local ballPart = ReplicatedStorage:FindFirstChild("playerBall")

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

-- General Server Setup
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
        -- Once The Character has been created go ahead and turn them into a ball
		turnPlayerIntoBall(player, character)
	end)
end)