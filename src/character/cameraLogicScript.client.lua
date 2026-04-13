local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local camera = workspace.CurrentCamera
local hrp = character:WaitForChild("HumanoidRootPart")

local offset = Vector3.new(0, 10, 20)
local smoothedPos = hrp.Position
local smoothedDir = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z).Unit

-- Allow other scripts to snap the camera to current position
_G.resetCamera = function()
    smoothedPos = hrp.Position
    smoothedDir = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z).Unit
end

RunService:BindToRenderStep("CustomCamera", 201, function(dt)
    if not hrp or not hrp.Parent then
        RunService:UnbindFromRenderStep("CustomCamera")
        return
    end

    camera.CameraType = Enum.CameraType.Scriptable

    local look = hrp.CFrame.LookVector
    local targetDir = Vector3.new(look.X, 0, look.Z)

    if targetDir.Magnitude > 0.01 then
        targetDir = targetDir.Unit
    else
        targetDir = smoothedDir
    end

    local dirSmoothing = 1 - math.exp(-5 * dt)
    smoothedDir = smoothedDir:Lerp(targetDir, dirSmoothing).Unit

    local targetPos = hrp.Position - smoothedDir * offset.Z + Vector3.new(0, offset.Y, 0)
    local posSmoothing = 1 - math.exp(-10 * dt)
    smoothedPos = smoothedPos:Lerp(targetPos, posSmoothing)

    camera.CFrame = CFrame.new(smoothedPos, smoothedPos + smoothedDir)
end)