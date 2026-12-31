-- Estela de todo lo que vuela: cinta a franjas, llama en la tobera y bocanadas de cómic.
-- El portador sobrevive al impacto para que la cinta y el humo terminen por sí solos.
local RunService = game:GetService("RunService")
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.Config.Effects)
local weapons = require(Shared.Config.Combat).Weapons
local Art = require(script.Parent.CelArt)
local Pool = require(script.Parent.EffectPool)
local profileFor = require(script.Parent.BurstProfiles)
local pending = {}
local folder = Instance.new("Folder")
folder.Name = "ProjectileTrails"
local v = Vector3.new
local cf = CFrame.new

-- Franjas de borde duro, del centro claro al contorno.
local function bands(colors)
	local list = { ColorSequenceKeypoint.new(0, colors.Core) }
	for _, row in { { 0.16, "Core", "Sun" }, { 0.4, "Sun", "Orange" }, { 0.7, "Orange", "Coral" } } do
		table.insert(list, ColorSequenceKeypoint.new(row[1], colors[row[2]]))
		table.insert(list, ColorSequenceKeypoint.new(row[1] + 0.01, colors[row[3]]))
	end
	table.insert(list, ColorSequenceKeypoint.new(1, colors.Coral))
	return ColorSequence.new(list)
end

-- La estela usa las mismas tintas que la explosión de su arma.
local profiles = {}
local function trailFor(id)
	local spec = Config.Weapons[id] and Config.Weapons[id].Trail
	local style = spec and Config.Trails[spec]
	if not style then
		return nil
	end
	if not profiles[id] then
		local profile = table.clone(style)
		local colors = profileFor(id, weapons[id].Explosion).Cel.Star.colors
		profile.Color = bands(colors)
		profile.Frames = style.Flame and Art.frames("Flame", colors, 3)
		profiles[id] = profile
	end
	return profiles[id]
end

----------------------------------------------------------------------
-- Bocanadas. Una reserva fija que se recicla por antigüedad.
----------------------------------------------------------------------
local smoke = Art.frames("Puff", Config.Palettes.Smoke, 2)
local puffs = {}
local cursor = 0

local function puff(position, size)
	if not Art.ready(smoke) then
		return
	end
	cursor = cursor % Pool.limits.Puffs + 1
	local item = puffs[cursor]
	if not item then
		item = { cel = Art.take(smoke[cursor % 3], folder) }
		puffs[cursor] = item
	end
	item.at = position
	item.size = size
	item.turn = math.random() * math.pi * 2
	item.start = os.clock()
end

local function drawPuffs(now)
	local rotation = workspace.CurrentCamera.CFrame.Rotation
	for _, item in puffs do
		local t = item.start and (now - item.start) / Config.PuffTime
		if t and t < 1 then
			local size = item.size * (0.55 + 0.75 * math.min(1, t * 3)) * (1 - t * t)
			Art.pose(
				item.cel,
				cf(item.at + Vector3.yAxis * t * 1.2) * rotation * CFrame.Angles(0, 0, item.turn),
				v(size, size, 1)
			)
		elseif t then
			item.start = nil
			Art.hide(item.cel)
		end
	end
end

----------------------------------------------------------------------
-- Cinta y llama
----------------------------------------------------------------------
local function create(profile)
	local part = Instance.new("Part")
	part.Name = "Exhaust"
	part.Size = Vector3.one * 0.1
	part.Anchored = true
	part.Transparency = 1
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	local trail = Instance.new("Trail")
	trail.Enabled = false
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position = Vector3.yAxis * profile.Width * 0.5
	b.Position = -a.Position
	a.Parent = part
	b.Parent = part
	trail.Attachment0 = a
	trail.Attachment1 = b
	trail.Lifetime = profile.Lifetime
	trail.Color = profile.Color
	trail.FaceCamera = true
	trail.Transparency = NumberSequence.new(0)
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.LightInfluence = 0
	trail.LightEmission = 0
	trail.MinLength = 0.1
	trail.Parent = part
	part.Parent = folder
	return { part = part, trail = trail }
end

local function hideFlames(slot)
	if slot.flames then
		for _, item in slot.flames do
			Art.hide(item)
		end
	end
end

local function reset(slot)
	slot.trail.Enabled = false
	slot.trail:Clear()
	hideFlames(slot)
	if slot.state then
		slot.state.slot = nil
		slot.state.skipped = true
	end
	slot.state = nil
	slot.stopped = nil
end
local pool = Pool.new(Pool.limits.TrailSlots, create, reset)

-- No se borra el registro con Removed. Una corrección puede reanudar el vuelo.
local function track(item)
	local profile = trailFor(item:GetAttribute("Weapon"))
	if profile then
		pending[item] = { profile = profile, owner = item:GetAttribute("Owner") }
		if profile.Frames then
			Art.ready(profile.Frames)
		end
	end
end

local function flame(slot, now, back)
	local profile = slot.profile
	if not slot.flames then
		if not Art.ready(profile.Frames) then
			return
		end
		slot.flames = {}
		for i, key in profile.Frames do
			slot.flames[i] = Art.take(key, slot.part)
		end
	end
	local index = math.floor(now * Config.Zones.Fire.FPS) % 4
	local frame, side = Art.along(slot.part.Position, back)
	for i, item in slot.flames do
		if i == index then
			Art.pose(item, frame, v(profile.Flame, profile.Flame * (0.5 + 1.1 * side), 1))
		else
			Art.hide(item)
		end
	end
end

local function update(slot, now)
	if slot.stopped then
		return now - slot.stopped < slot.profile.Lifetime
	end
	return true
end

local function step(dt)
	local now = os.clock()
	for item, state in pending do
		local slot = state.slot
		local profile = state.profile
		if not item.Parent or item:GetAttribute("Removed") then
			if slot then
				slot.trail.Enabled = false
				slot.stopped = now
				slot.state = nil
				hideFlames(slot)
				state.slot = nil
			end
			if not item.Parent then
				pending[item] = nil
			end
			state.skipped = nil
		elseif not state.skipped then
			local frame = item.CFrame * cf(0, 0, profile.Tail)
			local tier, priority = Pool.detail(state.owner, item.Position, 0)
			if not slot then
				slot = pool:take(profile, priority, now)
				if not slot then
					continue
				end
				slot.state = state
				slot.part.CFrame = frame
				slot.trail.Enabled = true
				state.slot = slot
				state.last = frame.Position
			else
				slot.priority = priority
				slot.part.CFrame = frame
			end
			if profile.Frames then
				flame(slot, now, frame.ZVector)
			end
			-- El humo se deja por distancia recorrida, no por fotograma.
			if
				profile.Puff
				and tier < 3
				and (frame.Position - state.last).Magnitude > Config.PuffGap * tier
				and (workspace.CurrentCamera.CFrame.Position - frame.Position).Magnitude
					> Config.PuffClear
			then
				state.last = frame.Position
				puff(frame * v(0, 0, profile.Flame), profile.Puff)
			end
		end
	end
	pool:step(now, dt, update)
	drawPuffs(now)
end

return function()
	folder.Parent = workspace
	local projectiles = workspace:WaitForChild("Projectiles")
	projectiles.ChildAdded:Connect(track)
	for _, item in projectiles:GetChildren() do
		track(item)
	end
	RunService:BindToRenderStep("ProjectileTrails", Enum.RenderPriority.Camera.Value + 1, step)
end
