-- Ranuras de arma. En táctil también sirven como botones para cambiar.
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.Config.Combat)
local Arsenal = require(Shared.Arsenal)
local ink = Color3.fromRGB(18, 31, 54)
local gold = Color3.fromRGB(255, 185, 69)
local pale = Color3.fromRGB(160, 178, 191)
local white = Color3.new(1, 1, 1)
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
local CELL = 140 -- Ancho de una ranura con su separación.
local NOTICE = 1.8 -- Segundos que se muestra el contenido de un paquete.

return function(gui, context)
	local bar = Instance.new("Frame")
	bar.Name = "WeaponBar"
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -18)
	bar.Size = UDim2.fromOffset(PER_ROW * CELL, 0)
	bar.AutomaticSize = Enum.AutomaticSize.Y
	bar.BackgroundTransparency = 1
	bar.Visible = false
	bar.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Wraps = true
	layout.Parent = bar
	-- Con muchas armas la barra se encoge para caber en pantallas pequeñas.
	local scale = Instance.new("UIScale")
	scale.Parent = bar
	local notice = Instance.new("TextLabel")
	notice.Name = "PickupNotice"
	notice.AnchorPoint = Vector2.new(0.5, 1)
	notice.Position = UDim2.new(0.5, 0, 1, -74)
	notice.Size = UDim2.fromOffset(320, 30)
	notice.BackgroundTransparency = 1
	notice.Font = Enum.Font.GothamBold
	notice.TextSize = 22
	notice.TextColor3 = gold
	notice.Visible = false
	notice.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Color = ink
	stroke.Thickness = 2
	stroke.Parent = notice

	local slots = {}
	for index in Config.Loadout do
		local button = Instance.new("TextButton")
		button.Name = "Slot" .. index
		button.LayoutOrder = index
		button.Size = UDim2.fromOffset(132, 46)
		button.BackgroundColor3 = ink
		button.Font = Enum.Font.GothamBold
		button.TextSize = 14
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = button
		local outline = Instance.new("UIStroke")
		outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		outline.Thickness = 2
		outline.Parent = button
		button.Parent = bar
		local touch = Instance.new("InputBinding")
		touch.UIButton = button
		touch.Parent = context:WaitForChild("WeaponSlot" .. index)
		slots[index] = { button = button, outline = outline }
	end

	local shownCharacter, shownBox
	local shownAmmo = 0
	local noticeUntil = 0
	return function(character)
		bar.Visible = character ~= nil
		notice.Visible = character ~= nil and os.clock() < noticeUntil
		if not character then
			return
		end
		local list = Arsenal.slots(character)
		scale.Scale = math.min(1, gui.AbsoluteSize.X * 0.94 / (math.min(#list, PER_ROW) * CELL))
		local current = character:GetAttribute("WeaponId")
		for index, slot in slots do
			local id = list[index]
			slot.button.Visible = id ~= nil
			if id then
				local active = id == current
				local ammo = Arsenal.ammo(character, id)
				local label = `{KEYS[index] or index}  {Config.Weapons[id].Label}`
				slot.button.Text = ammo and `{label} ×{ammo}` or label
				slot.button.BackgroundTransparency = active and 0.1 or 0.5
				slot.button.TextColor3 = active and white or pale
				slot.outline.Color = active and gold or pale
				slot.outline.Transparency = active and 0 or 0.6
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
