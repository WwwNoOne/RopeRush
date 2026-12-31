-- Armas que se llevan. En táctil las tarjetas también sirven para cambiar.
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.Config.Combat)
local Arsenal = require(Shared.Arsenal)
local Theme = require(script.Parent.Theme)
local Icon = require(script.Parent.WeaponIcon)
-- Teclas que no coinciden con su ranura.
local KEYS = {
	[10] = "0",
	[11] = "-",
	[12] = "T",
	[13] = "F",
	[14] = "G",
	[15] = "H",
	[16] = "Z",
	[17] = "X",
	[18] = "C",
	[19] = "V",
	[20] = "B",
	[21] = "N",
	[22] = "M",
}
local PER_ROW = 11
local CELL = 106 -- Ancho de una tarjeta con su separación.
local NOTICE = 1.8 -- Segundos que se muestra el contenido de un paquete.

local function createSlot(bar, context, index)
	local button, outline = Theme.card("TextButton", bar, 14, {
		Name = "Slot" .. index,
		LayoutOrder = index,
		Size = UDim2.fromOffset(88, 88),
		Text = "",
		AutoButtonColor = false,
		Visible = false,
	})
	local icon = Icon.new(button, {
		Size = UDim2.new(1, -8, 1, -22),
		Position = UDim2.fromOffset(4, 6),
	})
	local name = Theme.text(button, 13, {
		Name = "Label",
		Size = UDim2.new(1, -8, 0, 16),
		Position = UDim2.new(0, 4, 1, -19),
		TextScaled = true,
	})
	Theme.make("UITextSizeConstraint", name, { MaxTextSize = 13 })
	local key = Theme.card("TextLabel", button, 7, {
		Name = "Key",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(28, 22),
		Font = Theme.Font,
		TextSize = 15,
		TextColor3 = Theme.Ink,
		Text = KEYS[index] or tostring(index),
		ZIndex = 3,
	})
	local ammo = Theme.card("TextLabel", button, 11, {
		Name = "Ammo",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 8, 0, 12),
		Size = UDim2.fromOffset(38, 22),
		BackgroundColor3 = Theme.Coral,
		Font = Theme.Font,
		TextSize = 14,
		TextColor3 = Theme.White,
		ZIndex = 3,
	})
	local touch = Instance.new("InputBinding")
	touch.UIButton = button
	touch.Parent = context:WaitForChild("WeaponSlot" .. index)
	return { button = button, outline = outline, icon = icon, name = name, key = key, ammo = ammo }
end

return function(gui, context)
	local bar = Theme.make("Frame", gui, {
		Name = "WeaponBar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -18),
		Size = UDim2.fromOffset(PER_ROW * CELL, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
	})
	Theme.make("UIListLayout", bar, {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, CELL - 88),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Wraps = true,
	})
	-- Con muchas armas la barra se encoge para caber en pantallas pequeñas.
	local scale = Theme.make("UIScale", bar, {})
	local notice = Theme.text(gui, 30, {
		Name = "PickupNotice",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -138),
		Size = UDim2.fromOffset(420, 36),
		TextColor3 = Theme.Gold,
		Visible = false,
	})
	Theme.outline(notice, 3)

	local slots = {}
	for index in Config.Loadout do
		slots[index] = createSlot(bar, context, index)
	end

	local shownCharacter, shownBox
	local shownAmmo = 0
	local noticeUntil = 0
	return function(character, touch)
		bar.Visible = character ~= nil
		notice.Visible = character ~= nil and os.clock() < noticeUntil
		if not character then
			return
		end
		local list = Arsenal.slots(character)
		local size = gui.AbsoluteSize
		scale.Scale = math.min(
			math.clamp(size.Y / 720, 0.6, 1),
			size.X * 0.94 / (math.min(#list, PER_ROW) * CELL),
			#list > PER_ROW and 0.72 or 1
		)
		local current = character:GetAttribute("WeaponId")
		for index, slot in slots do
			local id = list[index]
			slot.button.Visible = id ~= nil
			if id then
				local active = id == current
				local ammo = Arsenal.ammo(character, id)
				slot.icon:show(id)
				slot.name.Text = Config.Weapons[id].Label
				slot.ammo.Text = ammo and "×" .. ammo or ""
				slot.ammo.Visible = ammo ~= nil
				slot.key.Visible = not touch
				slot.button.BackgroundColor3 = active and Theme.Cream or Theme.Sand
				slot.button.BackgroundTransparency = active and 0 or 0.25
				slot.outline.Color = active and Theme.Gold or Theme.Ink
				slot.outline.Thickness = active and 5 or 3
			end
		end
		-- La munición solo sube al abrir un paquete.
		if character ~= shownCharacter then
			shownCharacter, shownBox, shownAmmo = character, nil, 0
		end
		local box = character:GetAttribute("WeaponBox")
		local ammo = box and character:GetAttribute("WeaponAmmo") or 0
		if ammo > shownAmmo or (ammo > 0 and box ~= shownBox) then
			notice.Text = `¡{Config.Weapons[box].Label} ×{ammo}!`
			noticeUntil = os.clock() + NOTICE
		end
		shownBox, shownAmmo = box, ammo
	end
end
