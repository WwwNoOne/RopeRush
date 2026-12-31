local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Shared = game.ReplicatedStorage:WaitForChild("Shared")
require(Shared:WaitForChild("Simulation")).Start()
local setWeaponZoom = require(script.Effects.Flight)()
require(script.Effects.Explosion)()
require(script.Effects.Grenade)()
task.spawn(require(script.Effects.Launcher))
task.spawn(require(script.Effects.ProjectileTrails))
require(script.Effects.TeamOutline)()
require(script.Effects.Laser)()
task.spawn(require(script.Audio.Characters))
task.spawn(require(script.Audio.Projectiles))
require(script.Audio.World)()
task.spawn(require(script.Audio.Music).start)
task.spawn(require(script.Effects.Zones))
task.spawn(require(script.Effects.Hill))
task.spawn(require(script.Effects.Ambience))
task.spawn(require(script.Effects.Stations))
local aim = require(script.Input.Aim)
local Targeting = require(Shared.Grapple.Targeting)

local player = Players.LocalPlayer
local context = player:WaitForChild("GameplayContext")
local binding = context:WaitForChild("RushAim"):WaitForChild("Computed")
local gui = Instance.new("ScreenGui")
gui.Name = "RushHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")
local menu = require(script.UI.Menu)(player)
task.spawn(require(script.UI.RoundHud), gui, menu)
require(script.UI.Vitals)(gui, menu)
require(script.Effects.Pickup)(gui)
require(script.Audio.Panel)(gui)
local mint = Color3.fromRGB(80, 255, 222)
local ink = Color3.fromRGB(18, 31, 54)
local function round(item, color)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = item
	local outline = Instance.new("UIStroke")
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outline.Color = color
	outline.Thickness = 2
	outline.Parent = item
	return outline
end
local marker = Instance.new("Frame")
marker.Name = "Target"
marker.AnchorPoint = Vector2.new(0.5, 0.5)
marker.Size = UDim2.fromOffset(20, 20)
marker.BackgroundColor3 = ink
marker.BackgroundTransparency = 0.42
marker.Visible = false
marker.Parent = gui
local border = round(marker, mint)
local dot = Instance.new("Frame")
dot.AnchorPoint = marker.AnchorPoint
dot.Size = UDim2.fromOffset(5, 5)
dot.Position = UDim2.fromScale(0.5, 0.5)
dot.BackgroundColor3 = mint
dot.Parent = marker
round(dot, ink)

local crosshair = dot:Clone()
crosshair.Name = "Crosshair"
crosshair.Size = UDim2.fromOffset(6, 6)
crosshair.BackgroundColor3 = Color3.new(1, 1, 1)
crosshair.Visible = false
crosshair.Parent = gui

-- La cámara nativa ya procesa el movimiento del ratón cuando está centrado.
local captured = false
local cursorFree = false
context:WaitForChild("RushCursor").Pressed:Connect(function()
	if not GuiService.MenuIsOpen and not Input:GetFocusedTextBox() then
		cursorFree = not cursorFree
	end
end)

local function setMouseLook(active, unlocked)
	if active then
		Input.MouseBehavior = Enum.MouseBehavior.LockCenter
		Input.MouseIconEnabled = false
	elseif captured or unlocked then
		Input.MouseBehavior = Enum.MouseBehavior.Default
		Input.MouseIconEnabled = true
	end
	captured = active
end

local function button(action, label, right, bottom, size)
	local b = Instance.new("TextButton")
	b.Name = action.Name
	b.Text = label
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.new(1, -right, 1, -bottom)
	b.Size = UDim2.fromOffset(size, size)
	b.Font = Enum.Font.FredokaOne
	b.TextSize = 16
	b.TextColor3 = Color3.new(1, 1, 1)
	b.BackgroundColor3 = ink
	b.BackgroundTransparency = 0.2
	b.Parent = gui
	round(b, mint)
	local touch = Instance.new("InputBinding")
	touch.UIButton = b
	touch.Parent = action
	return b
end
local hook = button(context:WaitForChild("RushHook"), "Gancho", 93, 195, 76)
local float = button(context:WaitForChild("RushFloat"), "Planear", 171, 146, 66)
local fireWeapon = button(context:WaitForChild("WeaponFire"), "Disparar", 178, 224, 74)
local updateWeapon = require(script.Effects.Weapon)(gui, crosshair, context)
local character, params
-- Deja libre la línea de tiro por encima de la cabeza y vuelve al ojo al acercar el zoom.
local raisedSubject
local function updateViewOffset(camera, humanoid, active)
	if raisedSubject and (raisedSubject ~= humanoid or not active) then
		raisedSubject.CameraOffset = Vector3.zero
		raisedSubject = nil
	end
	if active then
		local zoom = (camera.CFrame.Position - camera.Focus.Position).Magnitude
		local height = 1.65 * math.clamp((zoom - 1) / 4, 0, 1)
		humanoid.CameraOffset = Vector3.new(0, height, 0)
		raisedSubject = humanoid
	end
end

-- Cada aparición mira hacia donde apunta su plataforma. La cámara nativa conservaría
-- la dirección anterior.
local function faceForward(spawned)
	local root = spawned:WaitForChild("HumanoidRootPart", 10)
	if not root then
		return
	end
	RunService.RenderStepped:Wait()
	local camera = workspace.CurrentCamera
	local look = root.CFrame.LookVector
	camera.CFrame =
		CFrame.lookAlong(camera.CFrame.Position, Vector3.new(look.X, -0.15, look.Z).Unit)
end
player.CharacterAdded:Connect(faceForward)

RunService:BindToRenderStep("RushAim", Enum.RenderPriority.Camera.Value + 2, function()
	local open = menu.isOpen()
	local touch = Input.PreferredInput == Enum.PreferredInput.Touch and not open
	hook.Visible = touch
	float.Visible = touch
	fireWeapon.Visible = touch
	local camera = workspace.CurrentCamera
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local controlling = camera
		and root
		and humanoid
		and humanoid.Health > 0
		and camera.CameraType == Enum.CameraType.Custom
		and camera.CameraSubject == humanoid
	local playing = controlling and not GuiService.MenuIsOpen and not Input:GetFocusedTextBox()
	local mouse = Input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	local unlocked = mouse and (cursorFree or open)
	updateViewOffset(camera, humanoid, controlling)
	setMouseLook(mouse and playing == true and not unlocked, unlocked)
	if not playing or unlocked or open then
		updateWeapon(nil, nil)
		setWeaponZoom(0)
		marker.Visible = false
		binding:Fire(Vector3.zero)
		return
	end
	if character ~= player.Character then
		character = player.Character
		params = Targeting.params(character)
	end
	local screen = camera.ViewportSize
	local anchor = root:GetAttribute("RushAnchor")
	float.Text = anchor and "Subir" or "Planear"
	local point = anchor or aim(camera, screen / 2, root, params)
	binding:Fire(point or Vector3.zero)
	setWeaponZoom(updateWeapon(camera, root, point and mint))
	marker.Visible = point ~= nil and not root.Parent:GetAttribute("WeaponPrepared")
	if marker.Visible then
		local pos = camera:WorldToViewportPoint(point)
		local offset = Vector2.new(pos.X, pos.Y) - screen / 2
		marker.Visible = pos.Z > 0 and offset.Magnitude > 18
		marker.Position = UDim2.fromOffset(
			math.clamp(pos.X, 18, math.max(18, screen.X - 18)),
			math.clamp(pos.Y, 96, math.max(96, screen.Y - 18)) -- Sin tapar el marcador.
		)
		border.Color = anchor and Color3.new(1, 1, 1) or mint
	end
end)
