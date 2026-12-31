-- Explosión dibujada: estrella del golpe, nube en cinco tiempos, anillo y piezas sueltas.
-- El anillo llega justo al radio de daño. Las aperturas sin daño no lo llevan.
local Art = require(script.Parent.CelArt)
local profileFor = require(script.Parent.BurstProfiles)
local weapons = require(game.ReplicatedStorage.Shared.Config.Combat).Weapons
local cf = CFrame.new
local rot = CFrame.Angles
local v = Vector3.new
local Burst = {}
local FRAMES = { 0.09, 0.4, 0.64, 0.84, 1 } -- Final de cada dibujo de la nube.

function Burst.ready(profile)
	local cel = profile.Cel
	return Art.ready(cel.Star, cel.Boom, cel.Pieces, cel.Ring or cel.Star)
end

-- Adelanta los moldes del arma visible y de sus posibles fragmentos.
function Burst.prepare(id)
	local weapon = weapons[id]
	if not weapon or not weapon.Explosion then
		return
	end
	Burst.ready(profileFor(id, weapon.Explosion))
	if weapon.Fragments then
		Burst.prepare(weapon.Fragments.Weapon)
	end
end

function Burst.clear(slot)
	if not slot.cels then
		return
	end
	for _, item in slot.cels do
		Art.hide(item)
	end
	for _, item in slot.boom do
		Art.hide(item)
	end
end

local function build(slot)
	local cel = slot.profile.Cel
	slot.boom = {}
	for i, key in cel.Boom do
		slot.boom[i] = Art.take(key, slot.part)
	end
	slot.cels = { star = Art.take(cel.Star, slot.part), pieces = Art.take(cel.Pieces, slot.part) }
	if cel.Ring then
		slot.cels.ring = Art.take(cel.Ring, slot.part)
	end
end

function Burst.time(profile)
	return profile.Wave.Time * 1.35
end

function Burst.draw(slot, age)
	if not slot.cels then
		build(slot)
	end
	local cel = slot.profile.Cel
	local items = slot.cels
	local r = slot.radius
	local camera = workspace.CurrentCamera.CFrame
	local center = slot.flash.Position
	local offset = camera.Position - center
	-- Al volar por el propio cohete la cámara queda dentro: los dibujos se retiran.
	local near = math.clamp(1.15 - offset.Magnitude / r, 0, 1)
	local lift = math.min(r * 0.3, offset.Magnitude * 0.4)
	local face = cf(center + slot.normal * r * 0.34 + (offset.Unit * lift)) * camera.Rotation
	local size = r * cel.Size
	local whole = Burst.time(slot.profile)

	local t = math.min(1, age / (whole * 0.42))
	local grow = 1 - 0.72 * (1 - t) ^ 4
	-- La estrella se encoge de golpe en vez de volverse transparente.
	local out = 1 - math.clamp((t - 0.55) / 0.45, 0, 1) ^ 2
	Art.pose(
		items.star,
		face * cf(0, 0, r * 0.04) * rot(0, 0, slot.angle),
		v(size * 1.12 * grow * out, size * 1.12 * grow * out, 1),
		if t >= 1 then 1 else near
	)

	t = age / whole
	local shown
	for i, last in FRAMES do
		if t < last then
			shown = i - 1
			break
		end
	end
	for i, item in slot.boom do
		if i == shown then
			local first = if i == 0 then 0 else FRAMES[i]
			local inside = (t - first) / (FRAMES[i + 1] - first)
			local scale = size * (0.86 + 0.14 * inside)
			Art.pose(item, face * rot(0, 0, slot.angle * 2 + i), v(scale, scale, 1), near)
		else
			Art.hide(item)
		end
	end

	if items.ring then
		t = math.min(1, age / (whole * 0.8))
		local scale = r * (1 - 0.85 * (1 - t) ^ 3)
		Art.pose(items.ring, slot.part.CFrame, v(scale, 1, scale), math.max(near, t ^ 3))
	end

	t = math.min(1, age / whole)
	if slot.tier == 1 then
		local scale = r * (0.23 + 1.0 * (1 - (1 - t) ^ 2))
		Art.pose(
			items.pieces,
			face * cf(0, r * (0.1 + 0.8 * t - 1.15 * t * t), r * 0.06) * rot(0, 0, slot.spin * t),
			v(scale, scale, 1),
			math.max(near, t ^ 9)
		)
	else
		Art.hide(items.pieces)
	end
end
return Burst
