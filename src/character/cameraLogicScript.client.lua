local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local camera = workspace.CurrentCamera

local hrp = character:WaitForChild("HumanoidRootPart")

-- Helper Function to Handle Camera Logic
local function cameraControl()
	camera.CameraType = Enum.CameraType.Scriptable

	local offset = Vector3.new(0, 10, 20)
	local smoothedPos = hrp.Position
	local smoothedDir = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z).Unit
	local connection

	-- Constantly Changing the Camera To Follow the Ball Smoothly
	connection = RunService.RenderStepped:Connect(function(dt)
		if not hrp or not hrp.Parent then
			connection:Disconnect()
			return
		end

		-- Read the live facing direction from the HRP (kept in sync by BodyGyro)
		local look = hrp.CFrame.LookVector
		local targetDir = Vector3.new(look.X, 0, look.Z)

		-- Guard against zero vector when character is pointing straight up/down
		if targetDir.Magnitude > 0.01 then
			targetDir = targetDir.Unit
		else
			targetDir = smoothedDir
		end

		-- Smooth the direction so the camera doesn't snap on sharp turns
		local dirSmoothing = 1 - math.exp(-5 * dt)
		smoothedDir = smoothedDir:Lerp(targetDir, dirSmoothing).Unit

		-- Position camera behind using the smoothed direction
		local targetPos = hrp.Position - smoothedDir * offset.Z + Vector3.new(0, offset.Y, 0)
		local posSmoothing = 1 - math.exp(-10 * dt)
		smoothedPos = smoothedPos:Lerp(targetPos, posSmoothing)

		camera.CFrame = CFrame.new(smoothedPos, smoothedPos + smoothedDir)
	end)
end

cameraControl()