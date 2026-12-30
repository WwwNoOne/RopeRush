-- Aspecto de los paquetes: una caja que gira y un aviso visible desde lejos.
-- La pieza del servidor es invisible y solo marca la posición.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local green = Color3.fromRGB(70, 200, 110)
local ink = Color3.fromRGB(18, 31, 54)
local white = Color3.new(1, 1, 1)
local SPIN, BOB = 1.4, 0.35
local pop = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function block(parent, size, color)
	local part = Instance.new("Part")
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Parent = parent
	return part
end

local function build(marker)
	local model = Instance.new("Model")
	model.Name = "PickupVisual"
	model.PrimaryPart = block(model, Vector3.one * 2.6, green)
	block(model, Vector3.new(2.8, 2.8, 0.6), white)
	block(model, Vector3.new(0.6, 2.8, 2.8), white)
	for _, part in model:GetChildren() do
		part.CFrame = marker.CFrame
	end
	model.Parent = workspace
	return model
end

-- Aviso en pantalla: se ve a través de las paredes para poder decidir si se va a por él.
local function createBadge(gui)
	local text = Instance.new("TextLabel")
	text.Name = "Pickup"
	text.AnchorPoint = Vector2.new(0.5, 0.5)
	text.Size = UDim2.fromOffset(28, 28)
	text.BackgroundColor3 = green
	text.Font = Enum.Font.GothamBold
	text.TextSize = 18
	text.TextColor3 = white
	text.Text = "?"
	text.Visible = false
	text.ZIndex = 0 -- Por debajo de la mira y los marcadores.
	text.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = text
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = ink
	stroke.Thickness = 2
	stroke.Parent = text
	return text
end

local function burst(position)
	local ball = block(workspace, Vector3.one * 2, green)
	ball.Shape = Enum.PartType.Ball
	ball.Material = Enum.Material.Neon
	ball.Position = position
	local tween = TweenService:Create(ball, pop, { Size = Vector3.one * 8, Transparency = 1 })
	tween.Completed:Once(function()
		ball:Destroy()
	end)
	tween:Play()
end

return function(gui)
	local shown = {} -- pieza del servidor -> modelo y aviso locales
	local function add(marker)
		if not shown[marker] and marker:IsDescendantOf(workspace) then
			shown[marker] = { model = build(marker), badge = createBadge(gui) }
		end
	end
	CollectionService:GetInstanceAddedSignal("Pickup"):Connect(add)
	CollectionService:GetInstanceRemovedSignal("Pickup"):Connect(function(marker)
		local item = shown[marker]
		if item then
			shown[marker] = nil
			burst(marker.Position)
			item.model:Destroy()
			item.badge:Destroy()
		end
	end)
	for _, marker in CollectionService:GetTagged("Pickup") do
		add(marker)
	end
	RunService:BindToRenderStep("Pickups", Enum.RenderPriority.Camera.Value + 1, function()
		local now = os.clock()
		local camera = workspace.CurrentCamera
		local character = Players.LocalPlayer.Character
		local playing = character ~= nil and character:GetAttribute("WeaponMatch") == true
		for marker, item in shown do
			local height = Vector3.yAxis * math.sin(now * 2) * BOB
			item.model:PivotTo(
				CFrame.new(marker.Position + height) * CFrame.Angles(0, now * SPIN, 0)
			)
			local point, visible =
				camera:WorldToViewportPoint(marker.Position + Vector3.yAxis * 3.4)
			item.badge.Visible = playing and visible
			item.badge.Position = UDim2.fromOffset(point.X, point.Y)
		end
	end)
end
