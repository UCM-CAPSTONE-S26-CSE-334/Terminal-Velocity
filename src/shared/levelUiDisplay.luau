local levelUiDisplay = {}

-- Creates a centered level prompt with title, description, answer input, and submit button
-- Returns a table with references to the UI elements and a signal for when the player submits
-- playerGui: the player's PlayerGui
-- levelInfo: a table with { title, text, correctAnswer, imageBool }
-- onSubmit: callback function that receives the player's typed answer as a number
function levelUiDisplay.createLevelPrompt(playerGui, levelInfo, onSubmit)
	local BG_CARD  = Color3.fromRGB(16, 18, 28)
	local BG_INPUT = Color3.fromRGB(22, 25, 38)
	local TEXT_HI  = Color3.fromRGB(235, 235, 245)
	local TEXT_MID = Color3.fromRGB(160, 162, 185)
	local BLUE     = Color3.fromRGB(59, 130, 246)

	-- ScreenGui
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "LevelPromptGui"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 20
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = playerGui

	-- Dim background overlay
	local overlay = Instance.new("Frame")
	overlay.Name = "Overlay"
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	overlay.BackgroundTransparency = 0.5
	overlay.BorderSizePixel = 0
	overlay.Parent = screenGui

	-- Main container (centered card, ZIndex above overlay so it receives input)
	local card = Instance.new("Frame")
	card.Name = "LevelCard"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.new(0.5, 0, 0.5, 0)
	card.Size = UDim2.new(0.7, 0, 0.6, 0)
	card.BackgroundColor3 = BG_CARD
	card.BackgroundTransparency = 0.03
	card.BorderSizePixel = 0
	card.ZIndex = 2
	card.Parent = screenGui

	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 12)
	cardCorner.Parent = card

	local cardStroke = Instance.new("UIStroke")
	cardStroke.Color = Color3.fromRGB(255, 255, 255)
	cardStroke.Thickness = 1
	cardStroke.Transparency = 0.88
	cardStroke.Parent = card

	-- Title (top-center of card)
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "TitleLabel"
	titleLabel.AnchorPoint = Vector2.new(0.5, 0)
	titleLabel.Position = UDim2.new(0.5, 0, 0, 20)
	titleLabel.Size = UDim2.new(0.9, 0, 0, 40)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = levelInfo.title
	titleLabel.TextColor3 = TEXT_HI
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 22
	titleLabel.TextWrapped = true
	titleLabel.Parent = card

	-- Thin separator below title
	local titleSep = Instance.new("Frame")
	titleSep.AnchorPoint = Vector2.new(0.5, 0)
	titleSep.Position = UDim2.new(0.5, 0, 0, 66)
	titleSep.Size = UDim2.new(0.88, 0, 0, 1)
	titleSep.BackgroundColor3 = Color3.fromRGB(48, 52, 75)
	titleSep.BorderSizePixel = 0
	titleSep.ZIndex = 3
	titleSep.Parent = card

	-- Description text (middle of card)
	local descLabel = Instance.new("TextLabel")
	descLabel.Name = "DescLabel"
	descLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	descLabel.Position = UDim2.new(0.5, 0, 0.45, 0)
	descLabel.Size = UDim2.new(0.85, 0, 0.45, 0)
	descLabel.BackgroundTransparency = 1
	descLabel.Text = levelInfo.text
	descLabel.TextColor3 = TEXT_MID
	descLabel.Font = Enum.Font.Gotham
	descLabel.TextSize = 16
	descLabel.TextWrapped = true
	descLabel.TextYAlignment = Enum.TextYAlignment.Top
	descLabel.Parent = card

	-- Bottom area: input + submit button
	local bottomContainer = Instance.new("Frame")
	bottomContainer.Name = "BottomContainer"
	bottomContainer.AnchorPoint = Vector2.new(0.5, 1)
	bottomContainer.Position = UDim2.new(0.5, 0, 1, -20)
	bottomContainer.Size = UDim2.new(0.85, 0, 0, 44)
	bottomContainer.BackgroundTransparency = 1
	bottomContainer.Parent = card

	-- Answer input box
	local inputBox = Instance.new("TextBox")
	inputBox.Name = "AnswerInput"
	inputBox.AnchorPoint = Vector2.new(0, 0.5)
	inputBox.Position = UDim2.new(0, 0, 0.5, 0)
	inputBox.Size = UDim2.new(0.7, -10, 1, 0)
	inputBox.BackgroundColor3 = BG_INPUT
	inputBox.BorderSizePixel = 0
	inputBox.Text = ""
	inputBox.PlaceholderText = "Type your answer..."
	inputBox.PlaceholderColor3 = Color3.fromRGB(85, 88, 115)
	inputBox.TextColor3 = TEXT_HI
	inputBox.Font = Enum.Font.Gotham
	inputBox.TextSize = 16
	inputBox.ClearTextOnFocus = false
	inputBox.Parent = bottomContainer

	local inputCorner = Instance.new("UICorner")
	inputCorner.CornerRadius = UDim.new(0, 8)
	inputCorner.Parent = inputBox

	local inputStroke = Instance.new("UIStroke")
	inputStroke.Color = BLUE
	inputStroke.Thickness = 1
	inputStroke.Transparency = 0.5
	inputStroke.Parent = inputBox

	local inputPadding = Instance.new("UIPadding")
	inputPadding.PaddingLeft = UDim.new(0, 12)
	inputPadding.PaddingRight = UDim.new(0, 12)
	inputPadding.Parent = inputBox

	-- Submit button
	local submitButton = Instance.new("TextButton")
	submitButton.Name = "SubmitButton"
	submitButton.AnchorPoint = Vector2.new(1, 0.5)
	submitButton.Position = UDim2.new(1, 0, 0.5, 0)
	submitButton.Size = UDim2.new(0.3, 0, 1, 0)
	submitButton.BackgroundColor3 = BLUE
	submitButton.BorderSizePixel = 0
	submitButton.Text = "Submit"
	submitButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	submitButton.Font = Enum.Font.GothamBold
	submitButton.TextSize = 16
	submitButton.AutoButtonColor = true
	submitButton.Parent = bottomContainer

	local submitCorner = Instance.new("UICorner")
	submitCorner.CornerRadius = UDim.new(0, 8)
	submitCorner.Parent = submitButton

	-- Feedback label (shows correct/incorrect after submit)
	local feedbackLabel = Instance.new("TextLabel")
	feedbackLabel.Name = "FeedbackLabel"
	feedbackLabel.AnchorPoint = Vector2.new(0.5, 1)
	feedbackLabel.Position = UDim2.new(0.5, 0, 1, -70)
	feedbackLabel.Size = UDim2.new(0.85, 0, 0, 30)
	feedbackLabel.BackgroundTransparency = 1
	feedbackLabel.Text = ""
	feedbackLabel.TextColor3 = TEXT_HI
	feedbackLabel.Font = Enum.Font.GothamBold
	feedbackLabel.TextSize = 16
	feedbackLabel.Parent = card

	-- Handle submit
	local function handleSubmit()
		local answer = tonumber(inputBox.Text)
		if answer == nil then
			feedbackLabel.Text = "Please enter a number"
			feedbackLabel.TextColor3 = Color3.fromRGB(251, 191, 36)
			return
		end

		if onSubmit then
			onSubmit(answer)
		end
	end

	submitButton.MouseButton1Click:Connect(handleSubmit)

	-- Also submit on pressing Enter
	inputBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			handleSubmit()
		end
	end)

	-- Return references so the caller can update or destroy the prompt
	return {
		screenGui = screenGui,
		card = card,
		titleLabel = titleLabel,
		descLabel = descLabel,
		inputBox = inputBox,
		submitButton = submitButton,
		feedbackLabel = feedbackLabel,

		-- Helper to destroy the entire prompt
		destroy = function()
			screenGui:Destroy()
		end,

		-- Helper to show feedback text
		showFeedback = function(message, color)
			feedbackLabel.Text = message
			feedbackLabel.TextColor3 = color
		end,
	}
end

return levelUiDisplay
