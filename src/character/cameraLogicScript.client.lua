local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local camera = workspace.CurrentCamera

local hrp = character:WaitForChild("HumanoidRootPart")

-- Helper Function to Handle Camera Logic
local function cameraControl()
    camera.CameraType = Enum.CameraType.Scriptable

    -- Capture stable direction once, ignore HRP rotation from physics
    local facingDir = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z).Unit
    local offset = Vector3.new(0, 10, 20)
    local smoothedPos = hrp.Position
    local connection

    -- Constantly Changing the Camera To Follow the Ball Smoothly
    connection = RunService.RenderStepped:Connect(function(dt)
        if not hrp or not hrp.Parent then
            connection:Disconnect()
            return
        end

        -- Position camera behind using stable direction
        local targetPos = hrp.Position - facingDir * offset.Z + Vector3.new(0, offset.Y, 0)
        local smoothing = 1 - math.exp(-10 * dt)
        smoothedPos = smoothedPos:Lerp(targetPos, smoothing)

        camera.CFrame = CFrame.new(smoothedPos, smoothedPos + facingDir)
    end)
end

cameraControl()