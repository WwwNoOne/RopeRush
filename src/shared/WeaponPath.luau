local Players = game:GetService("Players")
local WeaponPath = {}

-- La guía y el servidor recorren los mismos segmentos hasta el primer obstáculo.
-- Solo la vista previa necesita guardar los puntos intermedios.
function WeaponPath.cast(origin, direction, weapon, params, points)
	local remaining = weapon.Range
	if weapon.GravityScale == 0 then
		local ray = direction * remaining
		local hit = workspace:Raycast(origin, ray, params)
		local endpoint = hit and hit.Position or origin + ray
		if points then
			table.insert(points, endpoint)
		end
		return hit, endpoint
	end

	-- Para lanzamientos con caída, integrar la parábola en pasos cortos.
	local velocity = direction * weapon.Speed
	local gravity = Vector3.new(0, -workspace.Gravity * weapon.GravityScale, 0)
	local position = origin
	local dt = 1 / 30
	for _ = 1, math.ceil((weapon.Fuse or 6) / dt) do
		local segment = velocity * dt + gravity * (dt * dt / 2)
		if segment.Magnitude > remaining then
			segment = segment.Unit * remaining
		end
		local hit = workspace:Raycast(position, segment, params)
		position = hit and hit.Position or position + segment
		if points then
			table.insert(points, position)
		end
		remaining -= segment.Magnitude
		if hit or remaining <= 0.001 then
			return hit, position
		end
		velocity += gravity * dt
	end
	return nil, position
end

-- Direcciones de cada perdigón. El número de disparo gira el patrón, así que el
-- cliente dibuja los mismos que resuelve el servidor.
function WeaponPath.pellets(direction, weapon, shot)
	local count = weapon.Pellets or 1
	if count == 1 and not weapon.Spread then
		return { direction }
	end
	local aim = CFrame.lookAlong(Vector3.zero, direction)
	if count == 1 then
		-- Bala suelta: se desvía al azar, igual en el cliente y en el servidor.
		local random = Random.new(shot)
		local open = math.rad(weapon.Spread) * math.sqrt(random:NextNumber())
		local turn = random:NextNumber() * math.pi * 2
		return { (aim * CFrame.Angles(0, 0, turn) * CFrame.Angles(open, 0, 0)).LookVector }
	end
	local list = {}
	for index = 0, count - 1 do
		-- Espiral: reparte los perdigones por igual en todo el círculo.
		local open = math.rad(weapon.Spread) * math.sqrt(index / (count - 1))
		local turn = index * 2.39996 + shot * 1.7
		list[index + 1] = (aim * CFrame.Angles(0, 0, turn) * CFrame.Angles(open, 0, 0)).LookVector
	end
	return list
end

-- Direcciones al azar dentro de un cono. La semilla las repite en el cliente y en el
-- servidor.
function WeaponPath.scatter(direction, weapon, seed)
	if not weapon.Count then
		return { direction }
	end
	local random = Random.new(seed)
	local aim = CFrame.lookAlong(Vector3.zero, direction)
	local list = {}
	for index = 1, weapon.Count do
		local open = math.rad(weapon.Scatter) * math.sqrt(random:NextNumber())
		local turn = random:NextNumber() * math.pi * 2
		list[index] = (aim * CFrame.Angles(0, 0, turn) * CFrame.Angles(open, 0, 0)).LookVector
	end
	return list
end

function WeaponPath.damage(weapon, distance)
	local falloff = weapon.Falloff
	if not falloff then
		return weapon.Damage
	end
	local t = math.clamp((distance - falloff.Near) / (falloff.Far - falloff.Near), 0, 1)
	return weapon.Damage * (1 - (1 - falloff.MinFactor) * t)
end

-- Decide si el arma de un jugador afecta a otro. Sin dueño conocido afecta a todos.
-- Quien espera fuera de la ronda no puede intervenir en ella, ni al revés.
function WeaponPath.hostile(player, target, weapon)
	if player and player.Neutral ~= target.Neutral then
		return false
	end
	return not player or weapon.FriendlyFire or player.Neutral or player.Team ~= target.Team
end

-- Un accesorio también puede ser el primer contacto con un personaje.
function WeaponPath.enemy(player, part, weapon)
	local current = part.Parent
	while current and current ~= workspace do
		if current:IsA("Model") then
			local humanoid = current:FindFirstChildOfClass("Humanoid")
			if humanoid then
				if humanoid.Health <= 0 or current == player.Character then
					return nil
				end
				local target = Players:GetPlayerFromCharacter(current)
				if target and not WeaponPath.hostile(player, target, weapon) then
					return nil
				end
				return humanoid
			end
		end
		current = current.Parent
	end
	return nil
end

return WeaponPath
