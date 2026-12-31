-- Abre el menú del puesto en el que está el jugador y lo cierra al salir del círculo.
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Input = game:GetService("UserInputService")
local Theme = require(script.Parent.Theme)
-- Clave del puesto en Config/Lobby -> módulo que construye su panel.
local PANELS = {
	Weapons = script.Parent.Inventory,
	Shop = script.Parent.Shop,
}
local SIZE = Vector2.new(1040, 640)
local POP = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

return function(player)
	local gui = Theme.make("ScreenGui", nil, {
		Name = "MenuHUD",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 5,
		Enabled = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	gui.Parent = player:WaitForChild("PlayerGui")
	Theme.make("Frame", gui, {
		Name = "Shade",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Ink,
		BackgroundTransparency = 0.5,
	})
	local center = Theme.make("Frame", gui, {
		Name = "Center",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromOffset(SIZE.X, SIZE.Y),
		BackgroundTransparency = 1,
	})
	Theme.fit(center, gui, SIZE.X * 1.06, SIZE.Y * 1.14)
	local built = {}
	local current

	-- El botón B del mando cierra. El resto de controles sigue igual.
	local context = Theme.make("InputContext", player, {
		Name = "MenuContext",
		Priority = 1000,
		Enabled = false,
	})
	local back = Theme.make("InputAction", context, {
		Name = "MenuClose",
		Type = Enum.InputActionType.Bool,
	})
	Theme.make("InputBinding", back, { KeyCode = Enum.KeyCode.ButtonB })

	local menu = {}

	function menu.isOpen()
		return current ~= nil
	end

	function menu.close()
		if not current then
			return
		end
		current.frame.Visible = false
		current = nil
		gui.Enabled = false
		context.Enabled = false
		GuiService.SelectedObject = nil
	end

	local function open(station)
		menu.close()
		local panel = built[station]
		if not panel then
			panel = require(PANELS[station])(center, menu.close)
			panel.pop = Theme.make("UIScale", panel.frame, {})
			built[station] = panel
		end
		current = panel
		panel.frame.Visible = true
		gui.Enabled = true
		context.Enabled = true
		panel.pop.Scale = 0.86
		TweenService:Create(panel.pop, POP, { Scale = 1 }):Play()
		if panel.open then
			panel.open()
		end
		if Input.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = panel.first
		end
	end

	back.Pressed:Connect(menu.close)
	-- Cerrado a mano, no se vuelve a abrir hasta salir del círculo y entrar otra vez.
	player:GetAttributeChangedSignal("Station"):Connect(function()
		local station = player:GetAttribute("Station")
		if PANELS[station] then
			open(station)
		else
			menu.close()
		end
	end)
	RunService.RenderStepped:Connect(function(dt)
		if current and current.step then
			current.step(dt)
		end
	end)
	return menu
end
