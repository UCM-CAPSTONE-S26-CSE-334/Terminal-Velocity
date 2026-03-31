local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local camera = workspace.CurrentCamera

local hrp = character:WaitForChild("HumanoidRootPart")

-- Helper Function to remove player ability to move their camera on spawn
local function cameraControl()
    camera.CameraType = Enum.CameraType.Scriptable

    local offset = Vector3.new(0, 15, 10)
    local smoothedPos = hrp.Position -- initialize to current position
    local connection

    connection = RunService.RenderStepped:Connect(function(dt)
        if not hrp or not hrp.Parent then
            connection:Disconnect()
            return
        end

        -- Smoothly follow the player instead of snapping
        local targetPos = hrp.Position + offset
        local smoothing = 1 - math.exp(-10 * dt) -- adjustable: higher = snappier
        smoothedPos = smoothedPos:Lerp(targetPos, smoothing)

        camera.CFrame = CFrame.new(smoothedPos, hrp.Position)
    end)
end

cameraControl()