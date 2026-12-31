-- Sonidos que salen del estado de cada personaje: paredes, arma en marcha, aciertos y daño.
-- Solo lee atributos que ya publica la simulación.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game.ReplicatedStorage.Shared
local Combat = require(Shared.Config.Combat)
local Config = require(Shared.Config.Sounds)
local Mixer = require(script.Parent.Mixer)
local STREAM = 0.22 -- Tras la última llama, cuánto se mantiene el chorro.
local READY = 1 -- Las armas con menos recarga no avisan al terminarla.

local function walls(humanoid, root, own)
	local function on(name, sound)
		humanoid:GetAttributeChangedSignal(name):Connect(function()
			if humanoid:GetAttribute(name) then
				Mixer.play(sound, root, own)
			end
		end)
	end
	on("WallKickAt", "WallKick")
	on("WallLeapAt", "WallLeap")
	on("WallStart", "WallGrab")
end

-- Cada acierto seguido suena un poco más agudo.
local function feedback(character, humanoid)
	local chain, lastHit = 0, 0
	character:GetAttributeChangedSignal("WeaponHitAt"):Connect(function()
		local now = os.clock()
		chain = if now - lastHit < Config.Combo.Window then chain + 1 else 0
		lastHit = now
		Mixer.play("Hit", nil, true, math.min(Config.Combo.Max, 1 + chain * Config.Combo.Step))
	end)
	character:GetAttributeChangedSignal("WeaponKillAt"):Connect(function()
		Mixer.play("Kill", nil, true)
	end)
	local health = humanoid.Health
	humanoid.HealthChanged:Connect(function(value)
		if value <= 0 and health > 0 then
			Mixer.play("Death", nil, true)
		elseif value < health - 0.5 then
			Mixer.play("Hurt", nil, true)
		end
		health = value
	end)
end

-- Una corrección puede devolver una bala: solo cuenta otra caja o una subida mayor.
local function boxes(character, head, own)
	local box, ammo = character:GetAttribute("WeaponBox"), character:GetAttribute("WeaponAmmo") or 0
	local function check()
		local newBox = character:GetAttribute("WeaponBox")
		local newAmmo = character:GetAttribute("WeaponAmmo") or 0
		if newBox and newAmmo > 0 and (newBox ~= box or newAmmo > ammo + 1) then
			Mixer.play("Pickup", head, own)
		end
		box, ammo = newBox, newAmmo
	end
	character:GetAttributeChangedSignal("WeaponAmmo"):Connect(check)
end

-- Motor de la Gatling y chorro del lanzallamas.
local function engine(character, head)
	local spin, stream
	local streamUntil = 0
	character:GetAttributeChangedSignal("WeaponShots"):Connect(function()
		local id = character:GetAttribute("WeaponShotId")
		if Config.Weapons[id] and Config.Weapons[id].Stream then
			streamUntil = os.clock() + STREAM
			stream = stream or Mixer.loop(Config.Weapons[id].Stream, head)
		end
	end)
	return function(alive)
		local id = character:GetAttribute("WeaponPrepared")
		local sounds = Config.Weapons[id]
		if alive and sounds and sounds.Spin then
			spin = spin or Mixer.loop(sounds.Spin, head)
			local age = time() - (character:GetAttribute("WeaponPreparedAt") or 0)
			spin.speed = 0.6 + 0.5 * math.clamp(age / Combat.Weapons[id].Steady, 0, 1)
		elseif spin then
			Mixer.stop(spin)
			spin = nil
		end
		if stream and (not alive or os.clock() > streamUntil) then
			Mixer.stop(stream)
			stream = nil
		end
	end
end

-- Cambio de arma y clic al terminar la recarga o al estabilizar la mira.
local function handling(character)
	local shownId
	local reloading, steady = false, false
	return function()
		local id = character:GetAttribute("WeaponId")
		local weapon = Combat.Weapons[id]
		if not weapon then
			return
		end
		if id ~= shownId then
			if shownId then
				Mixer.play("Switch", nil, true)
			end
			shownId = id
			reloading, steady = false, false
		end
		local now = time()
		local wait = (character:GetAttribute("WeaponNextFire") or 0) - now
		local mine = character:GetAttribute("WeaponShotId") == id
		if wait > 0 then
			reloading = mine and weapon.FireInterval >= READY
		elseif reloading then
			reloading = false
			Mixer.play("Ready", nil, true)
		end
		if weapon.Laser then
			local held = character:GetAttribute("WeaponPrepared") == id
				and now - (character:GetAttribute("WeaponPreparedAt") or now) >= weapon.Steady
			if held and not steady and wait <= 0 then
				Mixer.play("Ready", nil, true, 1.3)
			end
			steady = held
		end
	end
end

local function setup(player, character)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	local humanoid = character:WaitForChild("Humanoid", 10)
	local head = character:WaitForChild("Head", 10)
	if not root or not humanoid or not head or not character.Parent then
		return
	end
	local own = player == Players.LocalPlayer
	walls(humanoid, root, own)
	boxes(character, head, own)
	local updateEngine = engine(character, head)
	local updateHandling
	if own then
		Mixer.play("Respawn", nil, true)
		feedback(character, humanoid)
		updateHandling = handling(character)
	end
	local connection = RunService.RenderStepped:Connect(function()
		updateEngine(humanoid.Health > 0)
		if updateHandling and humanoid.Health > 0 then
			updateHandling()
		end
	end)
	character.AncestryChanged:Connect(function()
		if not character:IsDescendantOf(workspace) then
			connection:Disconnect()
			updateEngine(false)
		end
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
end
