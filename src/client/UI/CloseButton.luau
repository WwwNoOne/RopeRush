-- Aspa roja de la esquina de un menú.
local Theme = require(script.Parent.Theme)

return function(panel, close)
	local button = Theme.card("TextButton", panel, 16, {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 18),
		Size = UDim2.fromOffset(52, 48),
		BackgroundColor3 = Theme.Coral,
		Font = Theme.Font,
		Text = "X",
		TextSize = 28,
		TextColor3 = Theme.White,
		ZIndex = 5,
	})
	button.Activated:Connect(close)
	return button
end
