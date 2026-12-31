-- Tienda sin hacer: un hueco negro que avisa de que está en obras. Aquí se comprarán armas
-- para equiparlas en el inventario.
local Theme = require(script.Parent.Theme)
local BLACK = Color3.new(0, 0, 0)

return function(parent, close)
	local panel = Theme.card("Frame", parent, 28, {
		Name = "Shop",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = BLACK,
		Visible = false,
	})
	Theme.text(panel, 34, {
		Position = UDim2.fromOffset(34, 18),
		Size = UDim2.fromOffset(400, 48),
		Text = "TIENDA",
		TextColor3 = Theme.White,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local mark = Theme.text(panel, 100, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.43),
		Size = UDim2.fromOffset(110, 110),
		Text = "?",
		TextColor3 = Theme.Gold,
	})
	-- El motor no dibuja letras de más de 100 puntos.
	Theme.make("UIScale", mark, { Scale = 3 })
	Theme.text(panel, 46, {
		Position = UDim2.fromScale(0, 0.72),
		Size = UDim2.new(1, 0, 0, 56),
		Text = "WORK IN PROGRESS",
		TextColor3 = Theme.White,
	})
	Theme.text(panel, 22, {
		Position = UDim2.fromScale(0, 0.82),
		Size = UDim2.new(1, 0, 0, 32),
		Text = "Pronto podrás comprar armas aquí",
		TextColor3 = Theme.Sand,
	})
	local first = require(script.Parent.CloseButton)(panel, close)
	return {
		frame = panel,
		first = first,
		step = function()
			mark.Rotation = math.sin(os.clock() * 2) * 7
		end,
	}
end
