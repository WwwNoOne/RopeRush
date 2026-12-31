-- Panel de escucha. Solo existe en Studio: un botón por sonido, para juzgarlos uno a uno.
-- Con el ratón hay que pulsar antes Alt, que libera el cursor.
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Sounds)
local Mixer = require(script.Parent.Mixer)
local Music = require(script.Parent.Music)
local ink = Color3.fromRGB(18, 31, 54)
local white = Color3.new(1, 1, 1)

local function button(parent, name, size)
	local item = Instance.new("TextButton")
	item.Name = name
	item.Text = name
	item.Size = size
	item.BackgroundColor3 = ink
	item.BackgroundTransparency = 0.1
	item.TextColor3 = white
	item.Font = Enum.Font.GothamBold
	item.TextSize = 13
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = item
	item.Parent = parent
	return item
end

return function(gui)
	if not RunService:IsStudio() then
		return
	end
	local toggle = button(gui, "Sonidos", UDim2.fromOffset(150, 34))
	toggle.Text = "Sonidos (Alt)"
	toggle.Position = UDim2.new(0, 12, 0.3, 0)
	local list = Instance.new("ScrollingFrame")
	list.Name = "SoundPanel"
	list.Position = UDim2.new(0, 12, 0.3, 40)
	list.Size = UDim2.new(0, 310, 0.5, 0)
	list.BackgroundColor3 = ink
	list.BackgroundTransparency = 0.5
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 6
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.Visible = false
	list.Parent = gui
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(145, 30)
	grid.CellPadding = UDim2.fromOffset(5, 5)
	grid.SortOrder = Enum.SortOrder.Name
	grid.Parent = list
	toggle.Activated:Connect(function()
		list.Visible = not list.Visible
	end)
	for index, track in Config.Music.Tracks do
		button(list, "Music " .. track.Name, UDim2.new()).Activated:Connect(function()
			Music.preview(index)
		end)
	end
	for name, spec in Config.Sounds do
		local item = button(list, name, UDim2.new())
		item.Activated:Connect(function()
			local camera = workspace.CurrentCamera.CFrame
			local position = camera.Position + camera.LookVector * 8
			if spec.Loop then
				task.delay(3, Mixer.stop, Mixer.loop(name, position))
			else
				Mixer.play(name, position, true)
			end
		end)
	end
end
