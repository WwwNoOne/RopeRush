-- Geometría de pared y borde. Nunca guarda una pieza que pueda desaparecer.
local Config = require(script.Parent.Parent.Config.Movement)
local Wall = Config.Wall
local Ledge = Config.Mantle
local UP = Vector3.yAxis
local Surface = {}

-- La cara debe seguir siendo sólida y fija. NoGrapple solo restringe la cuerda.
local function wallAt(origin, direction, params)
	local hit = workspace:Raycast(origin, direction, params)
	if hit and hit.Instance.Anchored and math.abs(hit.Normal.Y) < Wall.MaxNormalY then
		return hit
	end
	return nil
end

-- También busca a la altura de las piernas si el torso ya pasó el borde.
function Surface.find(position, steer, params, reach)
	local direction = steer.Unit * (reach or Wall.Reach)
	local hit = wallAt(position, direction, params)
		or wallAt(position - UP * Ledge.ReachBelow, direction, params)
	if not hit or -hit.Normal:Dot(steer.Unit) < Wall.ApproachDot then
		return nil
	end
	local forward = -Vector3.new(hit.Normal.X, 0, hit.Normal.Z).Unit
	return forward, position + forward * (hit.Position - position):Dot(forward)
end

-- Comprueba el torso y al menos una mano, también en la junta entre dos bloques.
function Surface.supported(contact, palm, params)
	local gap = -palm.Z
	local direction = contact.LookVector * (gap + 0.3)
	local height = contact.Position + UP * palm.Y
	local reach = contact.RightVector * palm.X
	local function matches(position)
		local hit = wallAt(position, direction, params)
		return hit
			and math.abs(hit.Distance - gap) < 0.25
			and hit.Normal:Dot(contact.LookVector) < -0.98
	end
	return matches(contact.Position) and (matches(height + reach) or matches(height - reach))
end

-- Barre el volumen del avatar. Primero sube por fuera, luego cruza por encima.
local function sweep(contact, feet, delta, params)
	local size = Vector3.new(Ledge.BodyWidth, feet + Ledge.Headroom, Ledge.BodyDepth)
	local center = contact + UP * ((Ledge.Headroom - feet) / 2)
	return workspace:Blockcast(center, size, delta, params)
end

function Surface.clear(contact, feet, delta, params)
	return delta.Magnitude < 0.001 or not sweep(contact, feet, delta, params)
end

-- Ajusta el arco bajo un techo sin reducir el empuje hacia la pared opuesta.
function Surface.kickSpeed(contact, feet, params)
	local gravity = Config.FlightGravity
	local ceiling = sweep(contact, feet, UP * (Wall.KickUp ^ 2 / (2 * gravity)), params)
	if not ceiling then
		return Wall.KickUp
	end
	return math.sqrt(2 * gravity * math.max(0, ceiling.Distance - Ledge.Clearance))
end

local function floorAt(origin, depth, params)
	local hit = workspace:Raycast(origin, -UP * depth, params)
	if hit and hit.Instance.Anchored and hit.Normal.Y >= Ledge.MinTopNormal then
		return hit.Position
	end
	return nil
end

-- Verifica labio, apoyo interior y espacio para ponerse de pie sin atravesar techos.
function Surface.landing(contact, palm, feet, params)
	local forward = contact.LookVector
	local edge = contact.Position - forward * palm.Z
	local lip = floorAt(
		edge + forward * Ledge.LipInset + UP * Ledge.ReachAbove,
		Ledge.ReachAbove + Ledge.ReachBelow,
		params
	)
	if not lip then
		return nil
	end
	local target = lip + forward * (Ledge.Depth - Ledge.LipInset)
	if not Surface.stillThere(target, params) then
		return nil
	end
	local rise = UP * (target.Y + feet + Ledge.Clearance - contact.Position.Y)
	if
		rise.Y <= 0
		or not Surface.clear(contact, feet, rise, params)
		or not Surface.clear(contact + rise, feet, forward * (Ledge.Depth - palm.Z), params)
	then
		return nil
	end
	return target
end

-- Revalida el apoyo durante todo el ascenso, también si se suelta un bloque.
function Surface.stillThere(target, params)
	local floor = floorAt(target + UP * 0.3, 0.6, params)
	return floor and math.abs(floor.Y - target.Y) < 0.1
end

return Surface
