local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local camera = workspace.CurrentCamera

local hrp = character:WaitForChild("HumanoidRootPart")

-- Helper Function to remove player ability to move their camera
local function cameraControl()
    -- Take full control of the camera
    camera.CameraType = Enum.CameraType.Scriptable

    -- Define your fixed offset and angle
    local offset = Vector3.new(0, 30, 20) -- above and behind
    local connection

    connection = RunService.RenderStepped:Connect(function()
        if not hrp or not hrp.Parent then
            connection:Disconnect()
            return
        end

        camera.CFrame = CFrame.new(hrp.Position + offset, hrp.Position)
    end)
end

cameraControl()