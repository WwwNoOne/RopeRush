-- Fogonazos, trazas, impactos y llamaradas de los disparos instantáneos. Cada uno es un
-- solo dibujo que se encoge al terminar, sin partículas ni piezas nuevas por bala.
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Effects)
local Art = require(script.Parent.CelArt)
local Pool = require(script.Parent.EffectPool)
local Contact = {}
local folder = workspace:FindFirstChild("ShotEffects") or Instance.new("Folder")
folder.Name = "ShotEffects"
folder.Parent = workspace
local v = Vector3.new
local cf = CFrame.new
local IVORY = Color3.fromRGB(255, 250, 220)
local fire = Config.Palettes.Fire

local inks = {}
local function palette(style)
	if not inks[style] then
		inks[style] = {
			Coral = style.Tip,
			Orange = style.Color,
			Sun = style.Color:Lerp(IVORY, 0.45),
			Core = IVORY,
		}
	end
	return inks[style]
end

local update = {}

-- Crece en un fotograma y se retrae hacia la boca. De lado se ve alargado y de frente, redondo.
function update.Flash(slot, _, t)
	local position = if slot.muzzle and slot.muzzle.Parent
		then slot.muzzle.Position
		else slot.position
	local frame, side = Art.along(position, slot.direction)
	local size = slot.size * (1 - 0.8 * t * t)
	Art.pose(slot.item, frame * cf(0, 0, 0.12), v(size, size * (0.75 + 0.75 * side), 1))
end

function update.Hit(slot, _, t)
	local size = slot.size * (1 - 0.6 * (1 - t) ^ 3) * (1 - math.max(0, t - 0.5) * 1.9)
	Art.pose(
		slot.item,
		cf(slot.position) * workspace.CurrentCamera.CFrame.Rotation * CFrame.Angles(0, 0, slot.turn),
		v(size, size, 1)
	)
end

-- La cola alcanza a la punta: se lee hacia dónde fue la bala.
function update.Trace(slot, _, t)
	local length = slot.length * (1 - t)
	local tail = slot.position + slot.direction * slot.length * t
	local out = workspace.CurrentCamera.CFrame.Position - tail
	local right = slot.direction:Cross(out)
	if length < 0.05 or right.Magnitude < 0.01 then
		Art.hide(slot.item)
		return
	end
	right = right.Unit
	Art.pose(
		slot.item,
		CFrame.fromMatrix(tail, right, right:Cross(slot.direction), -slot.direction),
		v(slot.size, 0.05, length)
	)
end

-- Una lengua de fuego viaja hasta el primer obstáculo y crece por el camino.
function update.Flame(slot, _, t)
	local frame, side = Art.along(slot.position + slot.direction * slot.length * t, slot.direction)
	local size = slot.size * (0.28 + 0.72 * t) * (1 - math.max(0, t - 0.72) * 2.4)
	Art.pose(
		slot.item,
		frame * CFrame.Angles(0, 0, slot.turn * 0.12) * cf(0, -size * 0.45, 0),
		v(size * 0.85, size * (0.85 + 1.05 * side), 1)
	)
end

local function create(profile)
	local item = Art.take(profile.Key, folder)
	return { part = item.part, item = item }
end
local function reset(slot)
	Art.hide(slot.item)
	slot.muzzle = nil
end
local pool = Pool.new(Pool.limits.ShotSlots, create, reset)

local function step(slot, now)
	local t = (now - slot.start) / slot.time
	if t >= 1 then
		return false
	end
	update[slot.profile.Key.kind](slot, now, t)
	return true
end

local profiles = {}
local function profileFor(key)
	if not profiles[key] then
		profiles[key] = { Key = key, Limit = Config.ShotLimit }
	end
	return profiles[key]
end

local function play(key, owner, position, state)
	if not Art.ready(key) then
		return
	end
	local _, priority = Pool.detail(owner, position, 0)
	local now = os.clock()
	local slot = pool:take(profileFor(key), priority, now)
	if not slot then
		return
	end
	slot.position = position
	slot.turn = math.random() * math.pi * 2
	for name, value in state do
		slot[name] = value
	end
	step(slot, now)
end

-- Encola los dibujos del arma visible para que el primer tiro ya los tenga.
function Contact.prepare(spec)
	local muzzle, impact = Config.Muzzles[spec.Muzzle], Config.Impacts[spec.Impact]
	if muzzle then
		Art.ready(Art.key("Flash", palette(muzzle)))
	end
	if impact then
		Art.ready(Art.key("Hit", palette(impact)))
	end
	if spec.Trace then
		Art.ready(Art.key("Trace", palette(muzzle)))
	end
end

function Contact.muzzle(spec, owner, muzzle, direction)
	local style = Config.Muzzles[spec.Muzzle]
	if style then
		play(Art.key("Flash", palette(style)), owner, muzzle.Position, {
			direction = direction,
			muzzle = if style.Release then nil else muzzle,
			size = style.Size * 1.9,
			time = style.Time * 1.3,
		})
	end
end

function Contact.impact(spec, owner, hit)
	local style = Config.Impacts[spec.Impact]
	if style and hit then
		play(Art.key("Hit", palette(style)), owner, hit.Position + hit.Normal * 0.25, {
			size = style.Size * 2.6,
			time = style.Time * 1.3,
		})
	end
end

function Contact.trace(spec, owner, origin, endpoint)
	local delta = endpoint - origin
	if spec.Trace and delta.Magnitude > 0.5 then
		play(Art.key("Trace", palette(Config.Muzzles[spec.Muzzle])), owner, origin, {
			direction = delta.Unit,
			length = delta.Magnitude,
			size = spec.Trace.Width,
			time = spec.Trace.Time,
		})
	end
end

local tongues = Art.frames("Flame", fire, 3)
local turn = 0
function Contact.flame(owner, origin, endpoint, spread)
	local delta = endpoint - origin
	local length = delta.Magnitude
	if length < 0.5 then
		return
	end
	turn = (turn + 1) % 4
	local flame = Config.Flame
	local cone = math.rad(spread) * math.sqrt(math.random())
	local aim = CFrame.lookAlong(origin, delta)
		* CFrame.Angles(0, 0, math.random() * math.pi * 2)
		* CFrame.Angles(cone, 0, 0)
	play(tongues[turn], owner, origin, {
		direction = aim.LookVector,
		length = length,
		size = math.min(flame.Size, 1.4 + length * 0.2),
		time = math.max(0.09, length / flame.Speed),
	})
end

RunService.RenderStepped:Connect(function(dt)
	if pool.size > 0 then
		pool:step(os.clock(), dt, step)
	end
end)
return Contact
