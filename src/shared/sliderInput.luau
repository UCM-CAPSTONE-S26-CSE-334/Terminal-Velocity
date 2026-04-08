local UserInputService = game:GetService("UserInputService")

local sliderInput = {}

-- State
local accelValue = 0
local dragging = false
local slider = nil -- set by init()

-- Reads --

function sliderInput.getAccelValue(): number
	return accelValue
end

-- Actions --

function sliderInput.reset()
	accelValue = 0
	dragging = false -- stop processing touch until the user lifts and re-touches
	if slider then
		slider.knob.Position = UDim2.new(0.5, 0, 0.5, 0)
		slider.fill.Size = UDim2.new(1, 0, 0, 0)
	end
end

local function updateSlider(inputY)
	local trackAbsPos = slider.track.AbsolutePosition.Y
	local trackAbsSize = slider.track.AbsoluteSize.Y

	local raw = math.clamp((inputY - trackAbsPos) / trackAbsSize, 0, 1)
	accelValue = 1 - (raw * 2)

	slider.knob.Position = UDim2.new(0.5, 0, raw, 0)

	if accelValue >= 0 then
		slider.fill.AnchorPoint = Vector2.new(0, 1)
		slider.fill.Position = UDim2.new(0, 0, 0.5, 0)
		slider.fill.Size = UDim2.new(1, 0, 0.5 - raw, 0)
		slider.fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
	else
		slider.fill.AnchorPoint = Vector2.new(0, 0)
		slider.fill.Position = UDim2.new(0, 0, 0.5, 0)
		slider.fill.Size = UDim2.new(1, 0, raw - 0.5, 0)
		slider.fill.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
	end
end

function sliderInput.init(sliderUI)
	slider = sliderUI

	slider.knob.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
		end
	end)

	slider.track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			updateSlider(input.Position.Y)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			updateSlider(input.Position.Y)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
end

return sliderInput