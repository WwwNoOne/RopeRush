-- Aspecto de todo el arsenal. Las mallas locales no participan en la simulación.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game.ReplicatedStorage.Shared
local WeaponModel = require(Shared.WeaponModel)
local Weapons = require(Shared.Config.Combat).Weapons
local Catalog = require(script.Parent.Parent.Weapons.Catalog)
local Cache = require(script.Parent.Parent.Weapons.MeshCache)
local Burst = require(script.Parent.CelBurst)
local Contact = require(script.Parent.Contact)
local looks = require(Shared.Config.Effects).Weapons
local Zone = require(script.Parent.CelZone)
local MAX_DISTANCE = 175
local held = {}
local airborne = {}
local white = Color3.new(1, 1, 1)

local function clear(player)
	local view = held[player]
	if not view then
		return
	end
	WeaponModel.visual[view.character] = nil
	local hidden = view.humanoid.Health <= 0 and 1 or 0
	view.fallback.LocalTransparencyModifier = hidden
	view.tip.LocalTransparencyModifier = hidden
	for _, item in view.items do
		Cache.release(item)
	end
	held[player] = nil
end

-- Los dibujos de la zona se cargan con el arma, antes de que caiga.
local function prepareZone(id)
	local zone = Weapons[id].Zone
	if zone then
		Zone.ready(zone.Kind, zone.Radius)
	end
end

-- Sustituye todas las piezas a la vez. Una malla que tarda no deja un arma incompleta.
local function mount(player, character, id)
	local spec = Catalog.held[id]
	local hand = WeaponModel.hand(character)
	local fallback = hand and hand:FindFirstChild(id)
	local tip = fallback and fallback:FindFirstChild("Muzzle")
	local torso = character:FindFirstChild("UpperTorso")
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not (tip and torso and root and humanoid and humanoid.Health > 0) then
		return
	end
	local ready = true
	for _, key in spec.parts do
		if not Cache.ready(key) then
			ready = false
		end
	end
	if not ready then
		return
	end
	local items = {}
	for _, key in spec.parts do
		table.insert(items, Cache.take(key, spec.scale))
	end
	local view = {
		character = character,
		hand = hand,
		torso = torso,
		root = root,
		humanoid = humanoid,
		fallback = fallback,
		tip = tip,
		id = id,
		spec = spec,
		items = items,
		body = items[1].part,
		spin = 0,
		rpm = 0,
	}
	held[player] = view
	Burst.prepare(id)
	prepareZone(id)
	Contact.prepare(looks[id])
	WeaponModel.visual[character] = view
	return view
end

local function ease(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Movimiento relativo al eje del arma. El tiempo sigue la cadencia real del disparo.
local function mechanism(view, item, phase, now, dt)
	local key = item.key
	local scale = view.spec.scale
	if key == "Rotor" then
		local active = view.character:GetAttribute("WeaponPrepared") == view.id
		local rate = active and 1 / Weapons.Gatling.Steady or -2.6
		view.rpm = math.clamp(view.rpm + rate * dt, 0, 1)
		view.spin = (view.spin + dt * view.rpm * 18) % (math.pi * 2)
		return CFrame.Angles(view.spin, 0, 0)
	elseif key == "Dish" then
		local pivot = Vector3.new(-0.55, 0.66, 0) * scale
		return CFrame.new(pivot)
			* CFrame.Angles(0, math.sin(now * 3.4) * 0.5, 0)
			* CFrame.new(-pivot)
	elseif key == "Pilot" then
		local angle = math.sin(now * 31) * 0.118
		local pivot = Vector3.new(3.49, -0.29, 0) * scale
		return CFrame.new(pivot) * CFrame.Angles(0, 0, angle) * CFrame.new(-pivot)
	elseif key == "Pump" or key == "Bolt" then
		local pull = ease((phase - 0.24) / 0.19) - ease((phase - 0.51) / 0.19)
		return CFrame.new(-scale * pull * (key == "Pump" and 0.39 or 0.25), 0, 0)
	elseif key == "Drum" then
		return CFrame.Angles(ease((phase - 0.22) / 0.25) * math.pi / 3, 0, 0)
	elseif key == "BounceTip" then
		return CFrame.new(-0.33 * scale * math.sin(phase * math.pi * 3) * (1 - phase) ^ 2, 0, 0)
	elseif view.spec.feed then
		return CFrame.new((ease((phase - 0.66) / 0.25) - 1) * view.spec.feed * scale, 0, 0),
			phase < 0.66
	end
	return CFrame.identity
end

-- El gancho tiene prioridad sobre la mano. Las cargas lanzadas reaparecen al rearmar.
local function draw(view, now, dt)
	local spec = view.spec
	local character = view.character
	local hand = view.hand.CFrame
	local pose = CFrame.fromMatrix(hand.Position, -hand.YVector, -hand.ZVector)
		* CFrame.new((spec.thrown and 0.34 or 0.1) * spec.scale, spec.height * spec.scale, 0)
	if view.root:GetAttribute("RushAnchor") then
		local back = view.torso.CFrame * CFrame.new(0, 0, 1.2) * CFrame.Angles(0, 0, math.rad(48))
		pose = CFrame.fromMatrix(back.Position, back.XVector, back.ZVector)
	end
	local shot = character:GetAttribute("WeaponShotId") == view.id
		and character:GetAttribute("WeaponShotAt")
	local phase = shot and math.clamp((now - shot) / Weapons[view.id].FireInterval, 0, 1) or 1
	local hidden = view.hand.LocalTransparencyModifier
	if spec.thrown then
		pose *= CFrame.Angles(0, 0, math.rad(28) * (1 - ease((phase - 0.76) / 0.24)))
		if phase < 0.76 then
			hidden = 1
		end
	end
	view.Position = pose * Vector3.new(spec.muzzle * spec.scale, 0, 0)
	view.fallback.LocalTransparencyModifier = 1
	view.tip.LocalTransparencyModifier = 1
	for i, item in view.items do
		local relative, hide = CFrame.identity, false
		if i > 1 then
			relative, hide = mechanism(view, item, phase, now, dt)
		end
		local part = item.part
		part.CFrame = pose * relative * item.offset
		part.LocalTransparencyModifier = hide and 1 or hidden
		if not part.Parent then
			part.Parent = workspace
		end
	end
end

-- Los anclajes, estelas, rebotes y avisos siguen perteneciendo al proyectil original.
local function track(part)
	local id = part:GetAttribute("Weapon")
	local key = Catalog.flying[id]
	if key and not airborne[part] then
		Burst.prepare(id)
		prepareZone(id)
		airborne[part] = { key = key, id = id }
	end
end

local function drawProjectile(part, state, camera)
	local item = state.item
	if not part.Parent then
		if item then
			Cache.release(item)
		end
		airborne[part] = nil
		return
	end
	-- La predicción puede revertir Removed. Conserva el registro hasta que
	-- el servidor quite la pieza y vuelve a mostrarla si se corrige el impacto.
	local removed = part:GetAttribute("Removed")
	local distance = (part.Position - camera.CFrame.Position).Magnitude
	if removed or distance > MAX_DISTANCE + (item and 15 or 0) then
		if item then
			Cache.release(item)
			state.item = nil
			state.frames = nil
			state.last = nil
		end
		part.LocalTransparencyModifier = removed and 1 or 0
		return
	end
	if not item then
		if not Cache.ready(state.key) then
			part.LocalTransparencyModifier = 0
			return
		end
		item = Cache.take(state.key, 1)
		state.item = item
		part.LocalTransparencyModifier = 1
	end
	local cf = part.CFrame
	local visual = item.part
	local spec = Catalog.held[state.id]
	if state.id == "Mine" then
		cf *= CFrame.Angles(0, 0, -math.pi / 2)
	elseif state.id == "FloatMine" and part:GetAttribute("ArmAt") then
		cf = CFrame.new(cf.Position) * CFrame.Angles(0, time() * 1.8, 0)
	elseif spec and not spec.thrown then
		cf = CFrame.fromMatrix(cf.Position, cf.LookVector, cf.UpVector)
	elseif state.id == "Banana" then
		cf *= CFrame.Angles(0, 0, time() * 9)
	end
	visual.CFrame = cf
	if state.id == "Molotov" then
		Zone.wick(state, cf, visual)
	end
	if part:GetAttribute("ArmAt") or part:GetAttribute("ExplodeAt") then
		local lit = part.Material == Enum.Material.Neon
		visual.Color = lit and part.Color or white
		visual.Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
	end
	if not visual.Parent then
		visual.Parent = workspace
	end
end

local function render(dt)
	local now = time()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local id = character and character.Parent and character:GetAttribute("WeaponId")
		local equipped = Catalog.held[id]
		local view = held[player]
		-- Margen de salida para evitar alternar los dos modelos cerca del límite.
		if equipped and player ~= Players.LocalPlayer then
			local torso = character:FindFirstChild("UpperTorso")
			equipped = torso
				and (camera.CFrame.Position - torso.Position).Magnitude
					< MAX_DISTANCE + (view and 15 or 0)
		end
		if
			view
			and (
				not equipped
				or view.id ~= id
				or view.character ~= character
				or not view.hand.Parent
				or not view.torso.Parent
				or view.humanoid.Health <= 0
			)
		then
			clear(player)
			view = nil
		end
		if equipped then
			view = view or mount(player, character, id)
			if view then
				draw(view, now, dt)
			end
		end
	end
	for part, state in airborne do
		drawProjectile(part, state, camera)
	end
end

return function()
	Players.PlayerRemoving:Connect(clear)
	RunService:BindToRenderStep("WeaponVisuals", Enum.RenderPriority.Camera.Value + 1, render)
	local folder = workspace:WaitForChild("Projectiles")
	folder.ChildAdded:Connect(track)
	for _, part in folder:GetChildren() do
		track(part)
	end
end
