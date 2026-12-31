local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Config = require(game.ReplicatedStorage.Shared.Config.Combat)
local Mixer = require(script.Parent.Parent.Audio.Mixer)
local weaponZoom = 0
local SCOPE = 15 -- Desde este zoom, el ratón se frena en proporción.
local aqua = Color3.fromRGB(57, 242, 233)
local white = Color3.fromRGB(226, 255, 252)

local function attachment(parent, position)
	local a = Instance.new("Attachment")
	a.Name = "Rush"
	a.Position = position
	a.Parent = parent
	return a
end

local function trail(part)
	local a = attachment(part, Vector3.new(-0.11, 0, 0))
	local b = attachment(part, Vector3.new(0.11, 0, 0))
	local line = Instance.new("Trail")
	line.Attachment0 = a
	line.Attachment1 = b
	line.Enabled = false
	line.FaceCamera = true
	line.Color = ColorSequence.new(white, aqua)
	line.LightEmission = 0.8
	line.Transparency = NumberSequence.new(0.25, 1)
	line.WidthScale = NumberSequence.new(1, 0)
	line.Lifetime = 0.19
	line.Parent = a
	return line
end

local function cable(hand, tip, width, color, transparency)
	local beam = Instance.new("Beam")
	beam.Attachment0 = hand
	beam.Attachment1 = tip
	beam.FaceCamera = true
	beam.Width0 = width
	beam.Width1 = width * 0.78
	beam.LightEmission = 0.65
	beam.LightInfluence = 0
	beam.Transparency = NumberSequence.new(transparency)
	beam.Color = ColorSequence.new(color)
	beam.Enabled = false
	beam.Parent = hand
	return beam
end

local function setup(player, character)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	local humanoid = character:WaitForChild("Humanoid", 10)
	local hand = character:WaitForChild("RightHand", 3)
		or character:FindFirstChild("Right Arm")
		or root
	if not root or not humanoid or player.Character ~= character or not character.Parent then
		return
	end
	local wrist = attachment(hand, Vector3.new(0, -0.23, 0))
	local tip = attachment(root, Vector3.zero)
	local core = cable(wrist, tip, 0.115, white, 0)
	local halo = cable(wrist, tip, 0.31, aqua, 0.68)
	local trails = {}
	for _, name in { "LeftFoot", "RightFoot", "LeftHand" } do
		local limb = character:FindFirstChild(name)
		if limb then
			table.insert(trails, trail(limb))
		end
	end
	local sparks = Instance.new("ParticleEmitter")
	sparks.Enabled = false
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(white, aqua)
	sparks.LightEmission = 1
	sparks.Speed = NumberRange.new(7, 28)
	sparks.Drag = 5
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Lifetime = NumberRange.new(0.12, 0.31)
	sparks.Size = NumberSequence.new(1.1, 0)
	sparks.Parent = tip
	local previous, age, connected = nil, 0, false
	local localPlayer = player == Players.LocalPlayer
	-- El viento sigue la velocidad y el trinquete, el cable que se recoge.
	local wind = localPlayer and Mixer.loop("Wind", nil, 0)
	local reel = localPlayer and Mixer.loop("Reel", nil, 0)
	local cableLength, pull = nil, 0
	local camera, baseFov, lastFov
	local function resetCamera()
		if
			camera
			and camera.Parent
			and lastFov
			and math.abs(camera.FieldOfView - lastFov) < 0.01
		then
			camera.FieldOfView = baseFov
		end
		lastFov = nil
		Input.MouseDeltaSensitivity = 1
	end
	local connection = RunService.RenderStepped:Connect(function(dt)
		local anchor = root:GetAttribute("RushAnchor")
		local flying = root:GetAttribute("RushFlying")
		local speed = root.AssemblyLinearVelocity.Magnitude
		if anchor ~= previous then
			age, connected = 0, false
			if anchor then
				Mixer.play("HookShoot", wrist, localPlayer)
			else
				Mixer.play("HookRelease", wrist, localPlayer)
			end
			core.Enabled = anchor ~= nil
			halo.Enabled = core.Enabled
			previous = anchor
		end
		if anchor then
			age += dt
			local t = math.min(age / 0.085, 1)
			tip.WorldPosition = wrist.WorldPosition:Lerp(anchor, t)
			core.CurveSize0 = (1 - t) * 5
			halo.CurveSize0 = core.CurveSize0
			if t == 1 and not connected then
				connected = true
				sparks:Emit(12)
				Mixer.play("HookLock", anchor, localPlayer)
			end
		end
		for _, line in trails do
			line.Enabled = (flying or anchor ~= nil) and speed > 57 or false
		end
		if not localPlayer then
			return
		end
		local rush = (flying or anchor) and math.clamp((speed - 22) / 102, 0, 1) or 0
		local alpha = 1 - math.exp(-dt * 6)
		wind.gain = rush
		wind.speed = 0.82 + 0.43 * rush
		local length = anchor and root:GetAttribute("RushLength")
		local rate = length and cableLength and (cableLength - length) / dt or 0
		cableLength = length
		pull += (rate - pull) * (1 - math.exp(-dt * 12))
		reel.gain = math.clamp((pull - 25) / 50, 0, 1)
		if camera ~= workspace.CurrentCamera then
			resetCamera()
			camera = workspace.CurrentCamera
		end
		if not camera or camera.CameraType == Enum.CameraType.Scriptable then
			resetCamera()
			return
		end
		if not lastFov or math.abs(camera.FieldOfView - lastFov) > 0.01 then
			baseFov = camera.FieldOfView
		end
		if rush == 0 and weaponZoom == 0 and math.abs(camera.FieldOfView - baseFov) < 0.05 then
			resetCamera()
			return
		end
		-- Un solo ajuste de cámara combina velocidad y zoom, sin acumularlos entre tiros.
		local targetFov = math.max(1, baseFov + 14 * rush - weaponZoom)
		local blend = weaponZoom > 0 and 1 - math.exp(-dt * Config.Feedback.ZoomResponse) or alpha
		camera.FieldOfView += (targetFov - camera.FieldOfView) * blend
		lastFov = camera.FieldOfView
		Input.MouseDeltaSensitivity = weaponZoom > SCOPE
				and math.clamp(
					math.tan(math.rad(lastFov / 2)) / math.tan(math.rad(baseFov / 2)),
					0.1,
					1
				)
			or 1
	end)
	character.AncestryChanged:Connect(function()
		if character:IsDescendantOf(workspace) then
			return
		end
		connection:Disconnect()
		if localPlayer then
			Mixer.stop(wind)
			Mixer.stop(reel)
		end
		resetCamera()
	end)
end

local function watch(player)
	player.CharacterAdded:Connect(function(character)
		setup(player, character)
	end)
	if player.Character then
		task.spawn(setup, player, player.Character)
	end
end

return function()
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	return function(degrees)
		weaponZoom = degrees
	end
end
