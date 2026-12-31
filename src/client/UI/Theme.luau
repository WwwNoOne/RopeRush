-- Estilo común de la interfaz: tarjetas crema con borde de tinta, como en la referencia
-- `assets/images/VAIVÉN_ Arena de ganchos.png`.
local Theme = {
	Ink = Color3.fromRGB(20, 27, 66),
	Cream = Color3.fromRGB(255, 247, 230),
	Sand = Color3.fromRGB(240, 226, 198),
	Ash = Color3.fromRGB(214, 208, 200),
	White = Color3.new(1, 1, 1),
	Gold = Color3.fromRGB(255, 200, 45),
	Teal = Color3.fromRGB(45, 200, 195),
	Coral = Color3.fromRGB(240, 85, 95),
	Muted = Color3.fromRGB(105, 112, 145),
	Font = Enum.Font.FredokaOne,
}

function Theme.make(class, parent, properties)
	local item = Instance.new(class)
	if item:IsA("GuiObject") then
		item.BorderSizePixel = 0
	end
	for name, value in properties do
		item[name] = value
	end
	item.Parent = parent
	return item
end

function Theme.round(item, radius)
	return Theme.make("UICorner", item, { CornerRadius = UDim.new(0, radius) })
end

function Theme.border(item, thickness, color)
	return Theme.make("UIStroke", item, {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = color or Theme.Ink,
		Thickness = thickness,
	})
end

-- Tarjeta crema redondeada.
function Theme.card(class, parent, radius, properties)
	local item = Theme.make(class, parent, { BackgroundColor3 = Theme.Cream })
	for name, value in properties do
		item[name] = value
	end
	Theme.round(item, radius)
	return item, Theme.border(item, 3)
end

function Theme.text(parent, size, properties)
	local item = Theme.make("TextLabel", parent, {
		BackgroundTransparency = 1,
		Font = Theme.Font,
		TextSize = size,
		TextColor3 = Theme.Ink,
		Text = "",
	})
	for name, value in properties do
		item[name] = value
	end
	return item
end

-- Contorno de las letras, para leerlas sobre el mapa o el líquido.
function Theme.outline(item, thickness)
	return Theme.make("UIStroke", item, { Color = Theme.Ink, Thickness = thickness or 2 })
end

-- Encoge un bloque para que quepa en pantallas pequeñas.
function Theme.fit(item, gui, width, height)
	local scale = Theme.make("UIScale", item, {})
	local function update()
		local size = gui.AbsoluteSize
		scale.Scale = math.clamp(math.min(size.X / width, size.Y / height), 0.45, 1)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	update()
	return scale
end

return Theme
