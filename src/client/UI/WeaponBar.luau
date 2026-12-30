-- Ranuras de arma. En táctil también sirven como botones para cambiar.
local Config = require(game.ReplicatedStorage.Shared.Config.Combat)
local ink = Color3.fromRGB(18, 31, 54)
local gold = Color3.fromRGB(255, 185, 69)
local pale = Color3.fromRGB(160, 178, 191)

return function(gui, context)
	local bar = Instance.new("Frame")
	bar.Name = "WeaponBar"
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -18)
	bar.AutomaticSize = Enum.AutomaticSize.XY
	bar.BackgroundTransparency = 1
	bar.Visible = false
	bar.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = bar
	local slots = {}
	for index, id in Config.Loadout do
		local slot = Instance.new("TextButton")
		slot.Name = id
		slot.LayoutOrder = index
		slot.Size = UDim2.fromOffset(104, 46)
		slot.BackgroundColor3 = ink
		slot.Font = Enum.Font.GothamBold
		slot.TextSize = 14
		slot.Text = `{index}  {Config.Weapons[id].Label}`
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = slot
		local outline = Instance.new("UIStroke")
		outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		outline.Thickness = 2
		outline.Parent = slot
		slot.Parent = bar
		local touch = Instance.new("InputBinding")
		touch.UIButton = slot
		touch.Parent = context:WaitForChild("WeaponSlot" .. index)
		slots[id] = { button = slot, outline = outline }
	end
	local shown
	return function(weaponId)
		bar.Visible = weaponId ~= nil
		if weaponId == shown then
			return
		end
		shown = weaponId
		for id, slot in slots do
			local active = id == weaponId
			slot.button.BackgroundTransparency = active and 0.1 or 0.5
			slot.button.TextColor3 = active and Color3.new(1, 1, 1) or pale
			slot.outline.Color = active and gold or pale
			slot.outline.Transparency = active and 0 or 0.6
		end
	end
end
