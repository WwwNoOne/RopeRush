-- Zonas que dañan mientras duran: fuego, ácido y gas. Solo el servidor las crea y
-- reparte su daño. El aspecto lo pone Effects/Zones en cada cliente.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.Config.Combat)
local WeaponPath = require(Shared.WeaponPath)
local Projectiles = require(Shared.Simulation.Projectiles)
local Stats = require(script.Parent.Parent.Lobby.Stats)
local Zones = {}

local TICK = 0.25 -- Segundos entre daños.
local DROP = 80 -- Caída máxima del líquido hasta encontrar suelo.
local UP = Vector3.yAxis
local folder = Instance.new("Folder")
folder.Name = "Zones"
local active = {} -- pieza -> { ownerId, shot, weapon, zone, endsAt }

-- Solo cuenta el escenario: ni personajes, ni proyectiles, ni piezas sin colisión.
local function sceneParams()
	local ignored = { folder, workspace.Projectiles }
	for _, player in Players:GetPlayers() do
		table.insert(ignored, player.Character)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignored
	params.RespectCanCollide = true
	return params
end

local function remove(part)
	active[part] = nil
	part:Destroy()
end

-- Lo que choca con una pared o un techo cae hasta el suelo que haya debajo.
local function ground(position, params)
	local hit = workspace:Raycast(position, UP * -DROP, params)
	return hit and hit.Position
end

function Zones.place(ownerId, shot, weaponId, position, normal)
	local weapon = Config.Weapons[weaponId]
	local zone = weapon.Zone
	local center = position + normal * (zone.Cloud and 3 or 1)
	if not zone.Cloud then
		center = ground(center, sceneParams())
	end
	if not center then
		return
	end
	local part = Instance.new("Part")
	part.Name = zone.Kind
	part.Size = Vector3.one
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CFrame = CFrame.new(center)
	part:SetAttribute("Weapon", weaponId)
	part:SetAttribute("Shot", shot)
	active[part] = {
		ownerId = ownerId,
		shot = shot,
		weapon = weapon,
		zone = zone,
		endsAt = time() + zone.Life,
	}
	part.Parent = folder
end

-- Prende el gas cercano. La llamarada es un proyectil que explota enseguida: así empuja,
-- daña y se ve como cualquier otra explosión, y puede prender la siguiente nube.
function Zones.ignite(position, radius)
	for part, data in active do
		local blast = data.zone.Ignites
		if blast and (part.Position - position).Magnitude < data.zone.Radius + radius then
			local owner = Players:GetPlayerByUserId(data.ownerId)
			local center = part.Position
			remove(part)
			if owner then
				Projectiles.create(owner, blast, center, UP * 0.1, data.shot + 0.5)
			end
		end
	end
end

function Zones.clear()
	for part in active do
		remove(part)
	end
end

local function inside(zone, center, position, params)
	local offset = position - center
	if zone.Cloud then
		if offset.Magnitude > zone.Radius then
			return false
		end
	elseif
		Vector3.new(offset.X, 0, offset.Z).Magnitude > zone.Radius
		or offset.Y < 0
		or offset.Y > zone.Height
	then
		return false
	end
	-- Una pared protege de lo que arde al otro lado.
	local eye = zone.Cloud and center or center + UP * 2
	return workspace:Raycast(eye, position - eye, params) == nil
end

-- Varias zonas del mismo tipo no suman: cuenta la que más daña.
local function burn(player, params)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return
	end
	local worst = {}
	for part, data in active do
		local owner = Players:GetPlayerByUserId(data.ownerId)
		local own = player == owner
		local zone = data.zone
		if
			(own or WeaponPath.hostile(owner, player, data.weapon))
			and inside(zone, part.Position, root.Position, params)
		then
			local amount = zone.Damage * TICK * (own and zone.SelfFactor or 1)
			local previous = worst[zone.Kind]
			if not previous or amount > previous.amount then
				worst[zone.Kind] = { amount = amount, owner = not own and owner or nil }
			end
		end
	end
	for _, hit in worst do
		local before = humanoid.Health
		humanoid:TakeDamage(hit.amount)
		local shooter = hit.owner and hit.owner.Character
		if shooter and humanoid.Health < before then
			shooter:SetAttribute("WeaponHitAt", time())
			if humanoid.Health <= 0 then
				shooter:SetAttribute("WeaponKillAt", time())
				Stats.kill(hit.owner, humanoid)
			end
		end
	end
end

local function update()
	local params = sceneParams()
	for part, data in active do
		if time() >= data.endsAt or not Players:GetPlayerByUserId(data.ownerId) then
			remove(part)
		elseif not data.zone.Cloud then
			-- Si rompen su suelo, cae al siguiente.
			local floor = ground(part.Position + UP, params)
			if not floor then
				remove(part)
			elseif (floor - part.Position).Magnitude > 0.1 then
				part.CFrame = CFrame.new(floor)
			end
		end
	end
	for part, data in active do
		if data.zone.Kind == "Fire" then
			Zones.ignite(part.Position, data.zone.Radius * 0.7)
		end
	end
	for _, player in Players:GetPlayers() do
		burn(player, params)
	end
end

function Zones.start()
	folder.Parent = workspace
	local elapsed = 0
	RunService.PostSimulation:Connect(function(dt)
		elapsed += dt
		if elapsed >= TICK then
			elapsed %= TICK
			if next(active) then
				update()
			end
		end
	end)
end

return Zones
