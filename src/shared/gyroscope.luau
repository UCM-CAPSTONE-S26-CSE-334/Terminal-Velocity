local UserInputService = game:GetService("UserInputService")

local gyroscope = {}

-- Constants
local TILT_DEADZONE = 0.03
local TILT_CURVE = 0.6
local TILT_MAX_INPUT = 0.7

-- State
local tiltValue = 0
local tiltOffset = 0
local rawTilt = 0

-- Reads --

function gyroscope.getTilt(): number
	return tiltValue
end

function gyroscope.isSupported(): boolean
	return UserInputService.GyroscopeEnabled
end

-- Actions --

function gyroscope.calibrate()
	tiltOffset = rawTilt
	tiltValue = 0
end

function gyroscope.init()
	if not UserInputService.GyroscopeEnabled then
		return
	end

	UserInputService.DeviceGravityChanged:Connect(function(gravity)
		rawTilt = gravity.Position.Z
		local adjusted = rawTilt - tiltOffset

		if math.abs(adjusted) < TILT_DEADZONE then
			tiltValue = 0
		else
			local sign = if adjusted >= 0 then 1 else -1
			local magnitude = math.abs(adjusted) - TILT_DEADZONE
			local normalized = math.clamp(magnitude / (TILT_MAX_INPUT - TILT_DEADZONE), 0, 1)
			local curved = normalized ^ TILT_CURVE

			tiltValue = sign * curved
		end
	end)
end

return gyroscope