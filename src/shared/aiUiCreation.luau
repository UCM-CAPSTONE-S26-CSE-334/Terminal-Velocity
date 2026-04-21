local ReplicatedStorage = game:GetService("ReplicatedStorage")

local aiUiCreation = {}

-- Creates and returns an AI Help overlay window parented to playerGui (hidden by default)
-- levelId: the level number used when invoking the server RemoteFunction
function aiUiCreation.createAIHelpWindow(playerGui, levelId)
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
	dimOverlay.BackgroundTransparency = 0.45
	dimOverlay.BorderSizePixel = 0
	dimOverlay.Parent = aiHelpGui

	local windowCard = Instance.new("Frame")
	windowCard.Name = "WindowCard"
	windowCard.AnchorPoint = Vector2.new(0.5, 0.5)
	windowCard.Position = UDim2.new(0.5, 0, 0.5, 0)
	windowCard.Size = UDim2.new(0.78, 0, 0.72, 0)
	windowCard.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
	windowCard.BackgroundTransparency = 0.05
	windowCard.BorderSizePixel = 0
	windowCard.Parent = aiHelpGui

	local windowCorner = Instance.new("UICorner")
	windowCorner.CornerRadius = UDim.new(0, 14)
	windowCorner.Parent = windowCard

	-- Title
	local titleLabel = Instance.new("TextLabel")
	titleLabel.AnchorPoint = Vector2.new(0.5, 0)
	titleLabel.Position = UDim2.new(0.5, 0, 0, 15)
	titleLabel.Size = UDim2.new(0.7, 0, 0, 36)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = "AI Help"
	titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 22
	titleLabel.Parent = windowCard

	-- Close (X) button
	local closeButton = Instance.new("TextButton")
	closeButton.AnchorPoint = Vector2.new(1, 0)
	closeButton.Position = UDim2.new(1, -12, 0, 12)
	closeButton.Size = UDim2.new(0, 36, 0, 36)
	closeButton.BackgroundColor3 = Color3.fromRGB(200, 55, 55)
	closeButton.BorderSizePixel = 0
	closeButton.Text = "✕"
	closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeButton.Font = Enum.Font.GothamBold
	closeButton.TextSize = 18
	closeButton.Parent = windowCard

	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 8)
	closeCorner.Parent = closeButton

	-- Scrollable AI response area
	local scrollFrame = Instance.new("ScrollingFrame")
	scrollFrame.AnchorPoint = Vector2.new(0.5, 0)
	scrollFrame.Position = UDim2.new(0.5, 0, 0, 62)
	scrollFrame.Size = UDim2.new(0.9, 0, 1, -130)
	scrollFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
	scrollFrame.BorderSizePixel = 0
	scrollFrame.ScrollBarThickness = 6
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollFrame.Parent = windowCard

	local scrollCorner = Instance.new("UICorner")
	scrollCorner.CornerRadius = UDim.new(0, 8)
	scrollCorner.Parent = scrollFrame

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
	responseLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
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

	local hintsButton = makeButton("Get Hints", Color3.fromRGB(0, 130, 230), 130)
	local solutionButton = makeButton("Get Example Solution", Color3.fromRGB(30, 170, 90), 170)
	local clearButton = makeButton("Clear Text", Color3.fromRGB(90, 90, 95), 115)

	-- Wire up buttons
	local aiHelpRemote = ReplicatedStorage:WaitForChild("GetAIHelp")

	local function setLoading()
		responseLabel.Text = "Loading response..."
		responseLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
	end

	local function handleAIRequest(promptId)
		setLoading()
		task.spawn(function()
			local ok, result = pcall(function()
				return aiHelpRemote:InvokeServer(levelId, promptId)
			end)
			if ok and result then
				responseLabel.Text = result
				responseLabel.TextColor3 = Color3.fromRGB(210, 210, 210)
			else
				responseLabel.Text = "Error: Could not reach the AI server."
				responseLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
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
		responseLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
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
