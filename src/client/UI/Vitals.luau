-- Vida del jugador, como un depósito que se vacía, y recordatorio de teclas.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Input = game:GetService("UserInputService")
local Theme = require(script.Parent.Theme)
local Liquid = require(script.Parent.Liquid)
local WIDTH, HEIGHT = 236, 28
local LOW = 0.35 -- Por debajo, el líquido se vuelve rojo y se agita.

local function hints(gui)
	local list = Theme.make("Frame", gui, {
		Name = "KeyHints",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -20),
		Size = UDim2.fromOffset(240, 90),
		BackgroundTransparency = 1,
	})
	Theme.fit(list, gui, 1100, 620)
	Theme.make("UIListLayout", list, {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	})
	local function row(order, key, keyWidth)
		local card = Theme.card("Frame", list, 10, {
			LayoutOrder = order,
			Size = UDim2.fromOffset(keyWidth + 100, 32),
		})
		local tab = Theme.card("TextLabel", card, 10, {
			Size = UDim2.new(0, keyWidth, 1, 0),
			Font = Theme.Font,
			TextSize = 17,
			TextColor3 = Theme.Ink,
			Text = key,
		})
		tab.ZIndex = 2
		return Theme.text(card, 17, {
			Position = UDim2.fromOffset(keyWidth, 0),
			Size = UDim2.new(1, -keyWidth, 1, 0),
		})
	end
	return list, row(1, "E", 38), row(2, "ESPACIO", 92)
end

return function(gui, menu)
	-- La barra nativa repetiría la vida en la esquina.
	task.spawn(function()
		while not pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Health, false) do
			task.wait(0.5)
		end
	end)
	local player = Players.LocalPlayer
	local holder = Theme.make("Frame", gui, {
		Name = "Vitals",
		AnchorPoint = Vector2.new(0, 1),
		Size = UDim2.fromOffset(WIDTH + 100, 56),
		BackgroundTransparency = 1,
		Visible = false,
	})
	Theme.fit(holder, gui, 1100, 620)
	local card = Theme.card("Frame", holder, 21, {
		Position = UDim2.fromOffset(24, 7),
		Size = UDim2.fromOffset(WIDTH + 74, 42),
	})
	local number = Theme.text(card, 22, {
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(0, 38, 1, 0),
	})
	local tank = Theme.card("Frame", card, HEIGHT // 2, {
		Position = UDim2.fromOffset(70, 7),
		Size = UDim2.fromOffset(WIDTH - 6, HEIGHT),
		BackgroundColor3 = Theme.Ink,
	})
	local liquid = Liquid.new(tank, {
		Width = WIDTH - 6,
		Height = HEIGHT,
		Radius = HEIGHT // 2,
		Color = Theme.Teal,
	})
	-- Cruz sobre un círculo: no hace falta subir ninguna imagen.
	local badge = Theme.card("Frame", holder, 26, {
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.fromOffset(52, 52),
	})
	local cross = {}
	for i, size in { Vector2.new(28, 10), Vector2.new(10, 28) } do
		cross[i] = Theme.make("Frame", badge, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(size.X, size.Y),
		})
		Theme.round(cross[i], 3)
	end
	local keys, hook, jump = hints(gui)
	local shown

	RunService.RenderStepped:Connect(function(dt)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local alive = humanoid ~= nil and root ~= nil and humanoid.Health > 0
		local kind = Input.PreferredInput
		keys.Visible = alive and kind == Enum.PreferredInput.KeyboardAndMouse and not menu.isOpen()
		if not alive then
			holder.Visible = false
			shown = nil
			return
		end
		local anchored = root:GetAttribute("RushAnchor") ~= nil
		hook.Text = anchored and "Soltar" or "Gancho"
		jump.Text = anchored and "Subir" or "Planear"
		local fraction = humanoid.Health / humanoid.MaxHealth
		-- En la sala nadie puede herirte: la vida solo estorbaría.
		holder.Visible = not menu.isOpen()
			and (fraction < 1 or not character:FindFirstChild("LobbyShield"))
		if shown ~= character then
			shown = character
			liquid:snap(fraction)
		end
		-- En táctil la esquina es del joystick.
		holder.Position = kind == Enum.PreferredInput.Touch and UDim2.fromOffset(16, 100)
			or UDim2.new(0, 20, 1, -20)
		local color = fraction <= LOW and Theme.Coral or Theme.Teal
		number.Text = tostring(math.ceil(humanoid.Health))
		liquid:color(color)
		cross[1].BackgroundColor3, cross[2].BackgroundColor3 = color, color
		liquid:step(dt, fraction, fraction <= LOW and 0.8 or 0)
	end)
end
