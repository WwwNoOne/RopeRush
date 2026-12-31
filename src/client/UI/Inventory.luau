-- Inventario: todas las armas y la ficha de la elegida. Pide el cambio al servidor y
-- muestra lo que este publica en el atributo `Equipped`.
local Players = game:GetService("Players")
local Shared = game.ReplicatedStorage.Shared
local Combat = require(Shared.Config.Combat)
local Arsenal = require(Shared.Arsenal)
local Inventory = require(Shared.Config.Inventory)
local Mixer = require(script.Parent.Parent.Audio.Mixer)
local Theme = require(script.Parent.Theme)
local Icon = require(script.Parent.WeaponIcon)
local Weapons = Combat.Weapons
local COLUMNS = 5
local CELL, GAP = 116, 12
local LOCKED = Color3.fromRGB(105, 108, 125) -- Oscurece el modelo de las que faltan.
local SPIN = 0.7 -- Radianes por segundo.

local function number(value)
	local text = string.format("%.1f", value):gsub("%.0$", ""):gsub("%.", ",")
	return text
end

-- Tres datos para comparar, sacados de la configuración real.
local function facts(weapon)
	local shard = weapon.Fragments and Weapons[weapon.Fragments.Weapon]
	local zone, blast = weapon.Zone, weapon.Explosion
	local damage
	if zone then
		damage = `{number(zone.Damage)} por segundo`
	elseif weapon.Damage then
		damage = (weapon.Pellets and `{weapon.Pellets} × ` or "") .. number(weapon.Damage)
	elseif shard then
		damage = `{weapon.Fragments.Count} × {number(shard.Explosion.Damage)}`
		if blast.Damage > 0 then
			damage = `{number(blast.Damage)} + {damage}`
		end
	else
		damage = (weapon.Count and `{weapon.Count} × ` or "") .. number(blast.Damage)
	end
	local area = zone and zone.Radius
		or blast and math.max(blast.Radius, shard and shard.Explosion.Radius or 0)
	return {
		{ "Daño", damage },
		area and { "Radio", `{number(area)} studs` } or { "Alcance", `{weapon.Range} studs` },
		weapon.Auto and { "Cadencia", `{number(1 / weapon.FireInterval)} por segundo` }
			or { "Recarga", `{number(weapon.FireInterval)} s` },
	}
end

return function(parent, close)
	local player = Players.LocalPlayer
	local remote = game.ReplicatedStorage:WaitForChild("EquipWeapon")
	local panel = Theme.card("Frame", parent, 28, {
		Name = "Inventory",
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	})
	Theme.text(panel, 34, {
		Position = UDim2.fromOffset(34, 18),
		Size = UDim2.fromOffset(500, 48),
		Text = "INVENTARIO",
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	require(script.Parent.CloseButton)(panel, close)

	local width = COLUMNS * CELL + (COLUMNS - 1) * GAP
	local grid = Theme.make("ScrollingFrame", panel, {
		Name = "Grid",
		Position = UDim2.fromOffset(24, 78),
		Size = UDim2.new(0, width + 28, 1, -98),
		BackgroundTransparency = 1,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = Theme.Ink,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	})
	-- Hueco para que el borde de las tarjetas no se corte.
	Theme.make("UIPadding", grid, {
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 6),
	})
	Theme.make("UIGridLayout", grid, {
		CellSize = UDim2.fromOffset(CELL, CELL),
		CellPadding = UDim2.fromOffset(GAP, GAP),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	local side = Theme.card("Frame", panel, 22, {
		Name = "Detail",
		Position = UDim2.new(1, -350, 0, 84),
		Size = UDim2.new(0, 326, 1, -108),
		BackgroundColor3 = Theme.Sand,
	})
	local big = Icon.new(side, {
		Position = UDim2.fromOffset(23, 8),
		Size = UDim2.fromOffset(280, 200),
	})
	local name = Theme.text(side, 32, {
		Position = UDim2.fromOffset(12, 206),
		Size = UDim2.new(1, -24, 0, 36),
	})
	local about = Theme.text(side, 17, {
		Position = UDim2.fromOffset(18, 244),
		Size = UDim2.new(1, -36, 0, 62),
		TextWrapped = true,
		TextColor3 = Theme.Muted,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	local rows = {}
	for i = 1, 3 do
		local row = Theme.make("Frame", side, {
			Position = UDim2.fromOffset(18, 312 + (i - 1) * 42),
			Size = UDim2.new(1, -36, 0, 36),
			BackgroundColor3 = Theme.Cream,
		})
		Theme.round(row, 10)
		rows[i] = {
			title = Theme.text(row, 17, {
				Position = UDim2.fromOffset(14, 0),
				Size = UDim2.fromScale(0.45, 1),
				TextColor3 = Theme.Muted,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			value = Theme.text(row, 18, {
				Position = UDim2.fromScale(0.35, 0),
				Size = UDim2.new(0.65, -14, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Right,
			}),
		}
	end
	local equip = Theme.card("TextButton", side, 16, {
		Name = "Equip",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.new(1, -36, 0, 58),
		Font = Theme.Font,
		TextSize = 26,
	})

	local cards = {}
	local selected
	local angle = 0
	local function refresh()
		local equipped = player:GetAttribute("Equipped")
		for id, card in cards do
			local owned = Arsenal.owned(player, id)
			card.tag.Visible = id == equipped or not owned
			card.tag.Text = owned and "✓" or "🔒"
			card.tag.BackgroundColor3 = owned and Theme.Teal or Theme.Ink
			card.icon.ImageColor3 = owned and Theme.White or LOCKED
			card.label.TextColor3 = owned and Theme.Ink or Theme.Muted
			card.button.BackgroundColor3 = id == selected and Theme.White
				or owned and Theme.Sand
				or Theme.Ash
			card.stroke.Color = id == selected and Theme.Gold or Theme.Ink
			card.stroke.Thickness = id == selected and 5 or 3
		end
		local free = Arsenal.owned(player, selected) and selected ~= equipped
		equip.Text = free and "EQUIPAR"
			or selected == equipped and "EQUIPADA"
			or "SE COMPRA EN LA TIENDA"
		equip.TextSize = Arsenal.owned(player, selected) and 26 or 19
		equip.BackgroundColor3 = free and Theme.Gold or Theme.Cream
		equip.TextColor3 = free and Theme.Ink or Theme.Muted
		equip.AutoButtonColor = free
	end
	local function choose(id)
		selected = id
		angle = 0
		big:show(id)
		name.Text = Weapons[id].Label
		about.Text = Inventory.Texts[id] or ""
		for i, fact in facts(Weapons[id]) do
			rows[i].title.Text, rows[i].value.Text = fact[1], fact[2]
		end
		refresh()
	end

	for order, id in Combat.Loadout do
		local button, stroke = Theme.card("TextButton", grid, 16, {
			Name = id,
			-- Las que ya se tienen van primero.
			LayoutOrder = Arsenal.owned(player, id) and order or order + #Combat.Loadout,
			Text = "",
			AutoButtonColor = false,
		})
		local icon = Icon.new(button, {
			Position = UDim2.fromOffset(6, 4),
			Size = UDim2.new(1, -12, 1, -30),
		})
		icon:show(id)
		local label = Theme.text(button, 15, {
			Position = UDim2.new(0, 6, 1, -26),
			Size = UDim2.new(1, -12, 0, 20),
			Text = Weapons[id].Label,
			TextScaled = true,
		})
		Theme.make("UITextSizeConstraint", label, { MaxTextSize = 15 })
		-- Marca de la equipada, o candado de la que falta por comprar.
		local tag = Theme.card("TextLabel", button, 9, {
			Position = UDim2.fromOffset(6, 6),
			Size = UDim2.fromOffset(28, 22),
			BackgroundColor3 = Theme.Teal,
			Font = Theme.Font,
			TextSize = 18,
			TextColor3 = Theme.White,
			ZIndex = 3,
		})
		cards[id] = { button = button, stroke = stroke, tag = tag, icon = icon.view, label = label }
		button.Activated:Connect(function()
			if selected ~= id then
				Mixer.play("Switch", nil, true)
				choose(id)
			end
		end)
	end
	equip.Activated:Connect(function()
		if Arsenal.owned(player, selected) and selected ~= player:GetAttribute("Equipped") then
			remote:FireServer(selected)
		end
	end)
	player:GetAttributeChangedSignal("Equipped"):Connect(refresh)

	local first = Inventory.Starter[1]
	return {
		frame = panel,
		first = cards[first].button,
		open = function()
			choose(player:GetAttribute("Equipped") or first)
		end,
		step = function(dt)
			angle += dt * SPIN
			big:turn(angle)
		end,
	}
end
