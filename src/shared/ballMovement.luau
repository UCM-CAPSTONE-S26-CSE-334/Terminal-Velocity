local RunService = game:GetService("RunService")

local ballMovement = {}

-- Constants
local MAX_ACCEL = 5
local MAX_SPEED = 70
local TURN_SPEED = 2.5
local TILT_SMOOTHING = 15
local FORCE_VIS_MAX = 5 -- the force value that fills the bar completely (tune to taste)

-- State (shared across respawns)
local currentSpeed = 0

-- Reads --

function ballMovement.getSpeed(): number
	return currentSpeed
end

-- Helpers --

-- Updates a single force line on the isometric visualizer
-- axisData: { forceLine, endDot, baseAngle, maxLength, dirX, dirY, value }
-- normalized: -1 to 1, displayValue: raw number for readout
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

-- Actions --

-- Sets up physics on a character using the provided input modules
-- gyroscope: module with .getTilt() -> number
-- sliderInput: module with .getAccelValue() -> number, .reset()
-- velocityLabel / accelLabel: TextLabel instances for the HUD
-- forceAxes: (optional) table from uiCreation.createForceVisualizer with X, Y, Z entries
function ballMovement.setup(character, gyroscope, sliderInput, velocityLabel, accelLabel, forceAxes)
	local hrp = character:WaitForChild("HumanoidRootPart")

	local look = hrp.CFrame.LookVector
	local facingAngle = math.atan2(look.X, look.Z)

	local bodyVel = Instance.new("BodyVelocity")
	bodyVel.MaxForce = Vector3.new(10000, 0, 10000)
	bodyVel.Velocity = Vector3.zero
	bodyVel.P = 1250
	bodyVel.Parent = hrp

	local bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(0, 50000, 0)
	bodyGyro.P = 10000
	bodyGyro.D = 500
	local initDir = Vector3.new(look.X, 0, look.Z).Unit
	bodyGyro.CFrame = CFrame.new(Vector3.zero, initDir)
	bodyGyro.Parent = hrp

	local smoothedTilt = 0

	local moveConnection
	moveConnection = RunService.Heartbeat:Connect(function(dt)
		if not hrp or not hrp.Parent then
			moveConnection:Disconnect()
			return
		end

		-- Speed
		local accelValue = sliderInput.getAccelValue()
		currentSpeed = currentSpeed + (accelValue * MAX_ACCEL * dt)

		if currentSpeed < 0 then
			currentSpeed = 0
			sliderInput.reset()
		elseif currentSpeed > MAX_SPEED then
			currentSpeed = MAX_SPEED
			sliderInput.reset()
		end

		-- Tilt smoothing
		local tiltSmoothing = 1 - math.exp(-TILT_SMOOTHING * dt)
		local tiltValue = gyroscope.getTilt()
		smoothedTilt = smoothedTilt + (tiltValue - smoothedTilt) * tiltSmoothing

		if tiltValue == 0 and math.abs(smoothedTilt) < 0.01 then
			smoothedTilt = 0
		end

		-- Steering (only when moving)
		if currentSpeed > 0.5 then
			local steerSign = if currentSpeed >= 0 then -1 else 1
			facingAngle = facingAngle + (smoothedTilt * TURN_SPEED * steerSign * dt)
		end

		-- Apply
		local facingDir = Vector3.new(math.sin(facingAngle), 0, math.cos(facingAngle))
		bodyVel.Velocity = facingDir * currentSpeed
		bodyGyro.CFrame = CFrame.new(Vector3.zero, facingDir)

		-- HUD
		velocityLabel.Text = string.format("%.1f studs/s", currentSpeed)
		accelLabel.Text = string.format("%.1f studs/s²", accelValue * MAX_ACCEL)

		-- Force visualizer
		if forceAxes then
			local accelForce = accelValue * MAX_ACCEL
			local forceX = facingDir.X * accelForce
			local forceZ = facingDir.Z * accelForce
			local gravityForce = -workspace.Gravity

			updateForceAxis(forceAxes.X, math.clamp(forceX / FORCE_VIS_MAX, -1, 1), forceX)
			updateForceAxis(forceAxes.Y, math.clamp(gravityForce / FORCE_VIS_MAX, -1, 1), gravityForce)
			updateForceAxis(forceAxes.Z, math.clamp(forceZ / FORCE_VIS_MAX, -1, 1), forceZ)
		end
	end)
end

return ballMovement