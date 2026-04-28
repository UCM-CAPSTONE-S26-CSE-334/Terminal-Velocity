local ReplicatedStorage = game:GetService("ReplicatedStorage")

local aiUiCreation = {}

function aiUiCreation.createAIHelpWindow(playerGui, levelId)
	local BG_CARD   = Color3.fromRGB(16, 18, 28)
	local BG_SCROLL = Color3.fromRGB(20, 22, 34)
	local TEXT_HI   = Color3.fromRGB(235, 235, 245)
	local TEXT_MID  = Color3.fromRGB(140, 142, 165)
	local BLUE      = Color3.fromRGB(59, 130, 246)
	local TEAL      = Color3.fromRGB(16, 185, 129)
	local NEUTRAL   = Color3.fromRGB(55, 58, 75)
	local RED       = Color3.fromRGB(220, 50, 50)

	local aiHelpGui = Instance.new("ScreenGui")
	aiHelpGui.Name = "AIHelpGui"
	aiHelpGui.ResetOnSpawn = false
	aiHelpGui.IgnoreGuiInset = true
	aiHelpGui.DisplayOrder = 30
	aiHelpGui.Enabled = false
	aiHelpGui.Parent = playerGui

	local dimOverlay = Instance.new("Frame")
	dimOverlay.Size = UDim2.new(1, 0, 1, 0)
	dimOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	dimOverlay.BackgroundTransparency = 0.5
	dimOverlay.BorderSizePixel = 0
	dimOverlay.Parent = aiHelpGui

	local windowCard = Instance.new("Frame")
	windowCard.Name = "WindowCard"
	windowCard.AnchorPoint = Vector2.new(0.5, 0.5)
	windowCard.Position = UDim2.new(0.5, 0, 0.5, 0)
	windowCard.Size = UDim2.new(0.78, 0, 0.72, 0)
	windowCard.BackgroundColor3 = BG_CARD
	windowCard.BackgroundTransparency = 0.03
	windowCard.BorderSizePixel = 0
	windowCard.Parent = aiHelpGui

	local windowCorner = Instance.new("UICorner")
	windowCorner.CornerRadius = UDim.new(0, 14)
	windowCorner.Parent = windowCard

	local windowStroke = Instance.new("UIStroke")
	windowStroke.Color = Color3.fromRGB(255, 255, 255)
	windowStroke.Thickness = 1
	windowStroke.Transparency = 0.88
	windowStroke.Parent = windowCard

	-- Title
	local titleLabel = Instance.new("TextLabel")
	titleLabel.AnchorPoint = Vector2.new(0.5, 0)
	titleLabel.Position = UDim2.new(0.5, 0, 0, 15)
	titleLabel.Size = UDim2.new(0.7, 0, 0, 36)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = "AI Help"
	titleLabel.TextColor3 = TEXT_HI
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 22
	titleLabel.Parent = windowCard

	-- Close (X) button
	local closeButton = Instance.new("TextButton")
	closeButton.AnchorPoint = Vector2.new(1, 0)
	closeButton.Position = UDim2.new(1, -12, 0, 12)
	closeButton.Size = UDim2.new(0, 36, 0, 36)
	closeButton.BackgroundColor3 = RED
	closeButton.BorderSizePixel = 0
	closeButton.Text = "✕"
	closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeButton.Font = Enum.Font.GothamBold
	closeButton.TextSize = 18
	closeButton.AutoButtonColor = true
	closeButton.Parent = windowCard

	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 8)
	closeCorner.Parent = closeButton

	-- Thin separator below title
	local titleSep = Instance.new("Frame")
	titleSep.AnchorPoint = Vector2.new(0.5, 0)
	titleSep.Position = UDim2.new(0.5, 0, 0, 57)
	titleSep.Size = UDim2.new(0.88, 0, 0, 1)
	titleSep.BackgroundColor3 = Color3.fromRGB(48, 52, 75)
	titleSep.BorderSizePixel = 0
	titleSep.Parent = windowCard

	-- Scrollable AI response area
	local scrollFrame = Instance.new("ScrollingFrame")
	scrollFrame.AnchorPoint = Vector2.new(0.5, 0)
	scrollFrame.Position = UDim2.new(0.5, 0, 0, 64)
	scrollFrame.Size = UDim2.new(0.9, 0, 1, -130)
	scrollFrame.BackgroundColor3 = BG_SCROLL
	scrollFrame.BorderSizePixel = 0
	scrollFrame.ScrollBarThickness = 4
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollFrame.Parent = windowCard

	local scrollCorner = Instance.new("UICorner")
	scrollCorner.CornerRadius = UDim.new(0, 8)
	scrollCorner.Parent = scrollFrame

	local scrollStroke = Instance.new("UIStroke")
	scrollStroke.Color = Color3.fromRGB(255, 255, 255)
	scrollStroke.Thickness = 1
	scrollStroke.Transparency = 0.92
	scrollStroke.Parent = scrollFrame

	local scrollPadding = Instance.new("UIPadding")
	scrollPadding.PaddingLeft = UDim.new(0, 12)
	scrollPadding.PaddingRight = UDim.new(0, 12)
	scrollPadding.PaddingTop = UDim.new(0, 10)
	scrollPadding.PaddingBottom = UDim.new(0, 10)
	scrollPadding.Parent = scrollFrame

	local responseLabel = Instance.new("TextLabel")
	responseLabel.Size = UDim2.new(1, 0, 0, 0)
	responseLabel.AutomaticSize = Enum.AutomaticSize.Y
	responseLabel.BackgroundTransparency = 1
	responseLabel.Text = "Press a button below to get help."
	responseLabel.TextColor3 = TEXT_MID
	responseLabel.Font = Enum.Font.Gotham
	responseLabel.TextSize = 15
	responseLabel.TextWrapped = true
	responseLabel.TextXAlignment = Enum.TextXAlignment.Left
	responseLabel.TextYAlignment = Enum.TextYAlignment.Top
	responseLabel.Parent = scrollFrame

	-- Bottom button row
	local buttonsContainer = Instance.new("Frame")
	buttonsContainer.AnchorPoint = Vector2.new(0.5, 1)
	buttonsContainer.Position = UDim2.new(0.5, 0, 1, -14)
	buttonsContainer.Size = UDim2.new(0.9, 0, 0, 44)
	buttonsContainer.BackgroundTransparency = 1
	buttonsContainer.Parent = windowCard

	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Horizontal
	listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	listLayout.Padding = UDim.new(0, 10)
	listLayout.Parent = buttonsContainer

	local function makeButton(text, color, width)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0, width, 1, 0)
		btn.BackgroundColor3 = color
		btn.BorderSizePixel = 0
		btn.Text = text
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 14
		btn.AutoButtonColor = true
		btn.Parent = buttonsContainer

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = btn

		return btn
	end

	local hintsButton    = makeButton("Get Hints", BLUE, 130)
	local solutionButton = makeButton("Get Example Solution", TEAL, 170)
	local clearButton    = makeButton("Clear Text", NEUTRAL, 115)

	-- Wire up buttons
	local aiHelpRemote = ReplicatedStorage:WaitForChild("GetAIHelp")

	local function setLoading()
		responseLabel.Text = "Loading response..."
		responseLabel.TextColor3 = Color3.fromRGB(95, 98, 120)
	end

	local function handleAIRequest(promptId)
		setLoading()
		task.spawn(function()
			local ok, result = pcall(function()
				return aiHelpRemote:InvokeServer(levelId, promptId)
			end)
			if ok and result then
				responseLabel.Text = result
				responseLabel.TextColor3 = Color3.fromRGB(210, 212, 230)
			else
				responseLabel.Text = "Error: Could not reach the AI server."
				responseLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
			end
		end)
	end

	hintsButton.MouseButton1Click:Connect(function()
		handleAIRequest(0)
	end)

	solutionButton.MouseButton1Click:Connect(function()
		handleAIRequest(1)
	end)

	clearButton.MouseButton1Click:Connect(function()
		responseLabel.Text = "Press a button below to get help."
		responseLabel.TextColor3 = TEXT_MID
	end)

	closeButton.MouseButton1Click:Connect(function()
		aiHelpGui.Enabled = false
	end)

	return {
		setVisible = function(visible)
			aiHelpGui.Enabled = visible
		end,
		destroy = function()
			aiHelpGui:Destroy()
		end,
	}
end

return aiUiCreation
