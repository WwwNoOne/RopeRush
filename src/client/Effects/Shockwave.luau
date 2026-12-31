-- Un aro hueco con destellos de cómic. Un molde de color por vértice, sin
-- texturas externas. Si faltan permisos siguen visibles las capas integradas.
local Weapons = script.Parent.Parent.Weapons
local Geometry = require(Weapons.Geometry)
local Cache = require(Weapons.MeshCache)
local pi = math.pi
local function polar(a, r, z)
	return Vector3.new(math.cos(a) * r, math.sin(a) * r, z or 0)
end

-- Cada familia se reconoce también por el contorno. Las coordenadas son
-- proporciones del radio del impacto, con el centro libre para la mira.
local function pattern(g, s, arc)
	local kind = s.Shape
	local up = Vector3.zAxis
	local step = 2 * pi / s.Points
	local function tri(a, b, c, col)
		g:triangle(a, b, c, col, up)
	end
	local function quad(a, b, c, d, col)
		g:quad(a, b, c, d, col, up)
	end
	local segmented = kind == "Sensor" or kind == "Sight" or kind == "Plate" or kind == "Crack"
	if not s.Open then
		local n = math.ceil(32 / s.Points) * s.Points
		for j = 0, n - 1 do
			local a, b = j * 2 * pi / n, (j + 1) * 2 * pi / n
			if segmented and j % (n / s.Points) == 0 then
				b -= 0.076
			end
			arc(a, b, 1, 0.974, s.Edge)
			arc(a, b, 0.974, kind == "Chevron" and 0.91 or 0.942, s.Rim)
			if kind == "Chevron" or kind == "Sight" then
				arc(a, b, 0.865, 0.847, s.Accent)
			end
		end
	end
	for i = 1, s.Points do
		local a = i * step
		local x = polar(a, 1)
		local y = polar(a + pi / 2, 1)
		local function p(r, w, z)
			return x * r + y * w + up * (z or 0.012)
		end
		local function bubble(center, r)
			for j = 1, 10 do
				local u, v = polar(pi * j / 5, 1), polar(pi * (j + 1) / 5, 1)
				quad(
					center + u * r,
					center + v * r,
					center + v * r * 0.64,
					center + u * r * 0.64,
					j <= 3 and s.Glint or s.Rim
				)
			end
		end
		local function shard(h, l, w)
			tri(p(l, 0), p(h, 0, 0.03), p(l + 0.09, w), s.Rim)
			tri(p(l, 0), p(h, 0, 0.03), p(l + 0.09, -w), s.Accent)
		end
		if kind == "Chevron" then
			for j = 0, 1 do
				local r = 0.48 + j * 0.18
				for _, side in { -1, 1 } do
					quad(
						p(r, 0.13 * side),
						p(r + 0.12, 0),
						p(r + 0.21, 0, 0.024),
						p(r + 0.09, 0.13 * side),
						j == 0 and s.Accent or s.Rim
					)
				end
			end
		elseif kind == "Bolt" or kind == "Crack" then
			quad(p(0.29, 0), p(0.62, -0.12), p(0.57, 0, 0.03), p(0.44, 0.035), s.Rim)
			tri(p(0.57, 0, 0.03), p(0.62, -0.12), p(0.49, 0.1), s.Rim)
			tri(p(0.49, 0.1), p(0.57, 0, 0.03), p(0.88, -0.014), s.Edge)
		elseif kind == "Peel" then
			for j = 0, 5 do
				local function curve(u, t)
					local f = math.sin(pi * u)
					return p(0.57 - 0.15 * f + t * 0.13 * f, (u - 0.5) * 0.52, 0.01 + 0.018 * f)
				end
				local u, v = j / 6, (j + 1) / 6
				quad(curve(u, 0), curve(v, 0), curve(v, 1), curve(u, 1), s.Rim)
				quad(curve(u, 1), curve(v, 1), curve(v, 1.38), curve(u, 1.38), s.Edge)
			end
			shard(0.9, 0.69, 0.06)
		elseif kind == "Plate" or kind == "Sensor" then
			local r = kind == "Plate" and 0.45 or 0.68
			quad(
				p(r, -0.085),
				p(0.87, -0.124),
				p(0.87, 0.124),
				p(r, 0.085, 0.03),
				i % 2 == 0 and s.Edge or s.Rim
			)
			if kind == "Sensor" then
				tri(p(0.39, 0), p(0.62, -0.1), p(0.62, 0.1, 0.03), s.Accent)
			else
				tri(p(0.69, -0.073, 0.04), p(0.805, 0, 0.04), p(0.69, 0.073, 0.04), s.Accent)
			end
		elseif kind == "Sight" then
			quad(p(0.44, -0.034), p(0.93, -0.034), p(0.93, 0.034), p(0.44, 0.034, 0.025), s.Glint)
			arc(a + 0.27, a + 0.43, 0.69, 0.63, s.Accent)
			arc(a + 0.43, a + 0.64, 0.69, 0.63, s.Accent)
		elseif kind == "Loop" or kind == "Vapor" or kind == "Drop" then
			local r = if i % 2 == 1 then 0.52 else 0.7
			bubble(p(r, 0, 0.03), if kind == "Vapor" then 0.19 else 0.123)
			if kind == "Drop" then
				tri(p(r - 0.24, 0), p(r - 0.08, 0.08), p(r - 0.08, -0.08), s.Accent)
			elseif kind == "Vapor" then
				bubble(p(0.74, 0.18), 0.057)
			else
				arc(a - 0.19, a + 0.19, 0.855, 0.814, s.Edge)
			end
		elseif kind == "Flame" then
			local r = i % 2 == 1 and 0.85 or 0.71
			tri(p(0.27, 0), p(0.54, -0.14), p(r, 0.085, 0.03), s.Edge)
			tri(p(0.32, 0, 0.035), p(0.55, 0.12, 0.035), p(r - 0.09, -0.02, 0.04), s.Rim)
			tri(p(0.41, 0.02, 0.05), p(0.54, -0.045, 0.05), p(0.69, 0.048, 0.05), s.Accent)
		elseif kind == "Split" then
			shard(0.64, 0.31, 0.061)
			quad(p(0.66, 0), p(0.766, -0.1), p(0.875, 0, 0.025), p(0.766, 0.1), s.Accent)
		else
			shard(0.89, 0.31, 0.085)
		end
	end
end

local function build(spec)
	local g = Geometry.new()
	if not g then
		return nil
	end
	local function arc(first, last, outer, inner, tint)
		g:quad(
			polar(first, outer),
			polar(last, outer),
			polar(last, inner),
			polar(first, inner),
			tint,
			Vector3.zAxis
		)
	end
	if spec.Shape then
		pattern(g, spec, arc)
		return g:finish("Shockwave")
	end
	for i = 0, 39 do
		local a = i * pi / 20
		local b = (i + 1) * pi / 20
		arc(a, b, 1, 0.979, spec.Edge)
		arc(a, b, 0.979, 0.948, spec.Rim)
		if i % 10 < 6 then
			arc(a, b, 0.89, 0.877, spec.Glint)
		end
	end
	-- Puntas desiguales. El centro queda libre y ningún vértice rebasa el radio.
	for i = 1, 10 do
		local a = (i + 0.13) * pi / 5
		local endRadius = if i % 2 == 0 then 0.86 else 0.68
		local left = polar(a - 0.087, 0.42, 0.014)
		local right = polar(a + 0.087, 0.42, 0.014)
		local tip = polar(a + 0.035, endRadius, 0.014)
		local base = polar(a, 0.3, 0.025)
		g:triangle(left, tip, base, spec.Edge, Vector3.zAxis)
		g:triangle(right, tip, base, if i % 3 == 0 then spec.Accent else spec.Rim, Vector3.zAxis)
		if i % 2 == 1 then
			g:quad(
				polar(a + 0.2, 0.7),
				polar(a + 0.25, 0.75),
				polar(a + 0.2, 0.83),
				polar(a + 0.15, 0.75),
				spec.Accent,
				Vector3.zAxis
			)
		end
	end
	return g:finish("Shockwave")
end

local Fire = require(script.Parent.CelFire)
local Wave = {}
local profileFor = require(script.Parent.BurstProfiles)
local weapons = require(game.ReplicatedStorage.Shared.Config.Combat).Weapons

-- Adelanta solo la geometría del arma visible y de sus posibles fragmentos.
function Wave.prepare(id)
	local weapon = weapons[id]
	if not weapon or not weapon.Explosion then
		return
	end
	local wave = profileFor(id, weapon.Explosion).Wave
	if wave.Cel then
		Fire.prepare()
	else
		Cache.ready(wave, build)
	end
	if weapon.Fragments then
		local sub = weapon.Fragments.Weapon
		Cache.ready(profileFor(sub, weapons[sub].Explosion).Wave, build)
	end
end

function Wave.draw(slot, age)
	local wave = slot.profile.Wave
	if not wave or slot.tier == 3 or age >= wave.Time then
		Fire.clear(slot)
		if slot.ring and slot.ring.Transparency < 1 then
			slot.ring.Transparency = 1
		end
		return
	end
	if wave.Cel then
		Fire.impact(slot, age)
		return
	end
	if not slot.ring then
		if not Cache.ready(wave, build) then
			return
		end
		local item = Cache.take(wave, 1)
		slot.ring = item.part
		slot.ringSize = item.part.Size
		slot.ring.Parent = slot.part
	end
	local t = age / wave.Time
	local camera = workspace.CurrentCamera
	local radius = slot.radius * (1 - 0.82 * (1 - t) ^ 3)
	local distance = (camera.CFrame.Position - slot.flash.Position).Magnitude
	local fade = math.clamp((t - 0.36) / 0.64, 0, 1)
	local near = math.clamp(1 - distance / slot.radius, 0, 1)
	slot.ring.Size = slot.ringSize * radius
	slot.ring.Transparency = math.max(near, fade, 0.06)
	slot.ring.CFrame = CFrame.new(slot.flash.Position)
		* camera.CFrame.Rotation
		* CFrame.Angles(0, 0, slot.angle + t * 0.21)
end
return Wave
