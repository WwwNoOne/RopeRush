-- Consume los impactos de la simulación autoritativa: daño, cajas sueltas y destrucción.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.Config.Combat)
local WeaponPath = require(Shared.WeaponPath)
local Destruction = require(script.Parent.Parent.Destruction.Destruction)
local Stats = require(script.Parent.Parent.Lobby.Stats)
local Zones = require(script.Parent.Zones)

local function factor(blast, distance)
	-- El centro del cuerpo queda a unos 1,5 studs de su superficie.
	local t = math.clamp((distance - 1.5) / (blast.Radius - 1.5), 0, 1)
	return 1 - (1 - blast.MinFactor) * t
end

local function hurt(owner, weapon, position)
	local blast = weapon.Explosion
	if blast.Damage == 0 then
		return
	end
	local shooter = owner and owner.Character
	local seen = {}
	local confirmed, killed = false, false
	for _, part in workspace:GetPartBoundsInRadius(position, blast.Radius) do
		local model = part:FindFirstAncestorOfClass("Model")
		local humanoid = model and model:FindFirstChildOfClass("Humanoid")
		-- Un accesorio pertenece al personaje que lo lleva.
		if not humanoid and part.Parent and part.Parent:IsA("Accessory") then
			model = part.Parent.Parent
			humanoid = model and model:FindFirstChildOfClass("Humanoid")
		end
		if humanoid and not seen[humanoid] then
			seen[humanoid] = true
			local root = model:FindFirstChild("HumanoidRootPart")
			local target = Players:GetPlayerFromCharacter(model)
			local own = model == shooter
			if
				root
				and humanoid.Health > 0
				and (own or not target or WeaponPath.hostile(owner, target, weapon))
			then
				local amount = blast.Damage * factor(blast, (root.Position - position).Magnitude)
				local before = humanoid.Health
				humanoid:TakeDamage(own and amount * blast.SelfFactor or amount)
				confirmed = confirmed or (not own and humanoid.Health < before)
				if not own and humanoid.Health <= 0 then
					killed = true
					Stats.kill(owner, humanoid)
				end
			end
		elseif not humanoid and not part.Anchored and part:IsDescendantOf(workspace.Greybox) then
			local offset = part.Position - position
			local away = offset.Magnitude > 0.1 and offset.Unit or Vector3.yAxis
			part:ApplyImpulse(
				(away + Vector3.yAxis * 0.4).Unit * blast.Push * 0.7 * part.AssemblyMass
			)
		end
	end
	if confirmed and shooter then
		shooter:SetAttribute("WeaponHitAt", time())
		if killed then
			shooter:SetAttribute("WeaponKillAt", time())
		end
	end
end

return function()
	local folder = workspace:WaitForChild("Projectiles")
	-- Solo avisa del efecto visual. El cliente nunca decide nada con este evento.
	local event = Instance.new("RemoteEvent")
	event.Name = "ExplosionEffect"
	event.Parent = game.ReplicatedStorage
	Destruction.start()
	Zones.start()
	RunService.PostSimulation:Connect(function()
		for _, item in folder:GetChildren() do
			if not item:GetAttribute("Removed") then
				continue
			end
			local position = item:GetAttribute("Impact")
			local weaponId = item:GetAttribute("Weapon")
			local ownerId, shot = item:GetAttribute("Owner"), item:GetAttribute("Shot")
			local normal = item:GetAttribute("Normal")
			item:Destroy()
			local weapon = Config.Weapons[weaponId]
			if position and weapon then
				event:FireAllClients(ownerId, shot, weaponId, position, normal)
				hurt(Players:GetPlayerByUserId(ownerId), weapon, position)
				Destruction.blast(position, normal, weapon.Explosion.Crater)
				if weapon.Explosion.Damage > 0 then
					Zones.ignite(position, weapon.Explosion.Radius)
				end
				if weapon.Zone then
					Zones.place(ownerId, shot, weaponId, position, normal)
				end
			end
		end
	end)
end
