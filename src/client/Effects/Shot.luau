-- Render local de un disparo ya aceptado o predicho. Nunca decide el daño.
local Players = game:GetService("Players")
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.Config.Combat)
local Effects = require(Shared.Config.Effects)
local WeaponPath = require(Shared.WeaponPath)
local WeaponModel = require(Shared.WeaponModel)
local Contact = require(script.Parent.Contact)
local Sounds = require(Shared.Config.Sounds)
local Mixer = require(script.Parent.Parent.Audio.Mixer)

-- Un fogonazo por disparo, incluso con varios perdigones o cohetes.
return function(character)
	local id = character:GetAttribute("WeaponShotId") or character:GetAttribute("WeaponId")
	local spec = Effects.Weapons[id]
	local weapon = Config.Weapons[id]
	local direction = character:GetAttribute("WeaponShotDirection")
	local muzzle = WeaponModel.muzzle(character)
	local head = character:FindFirstChild("Head")
	if head and Sounds.Weapons[id] then
		Mixer.list(Sounds.Weapons[id].Fire, head, Mixer.isLocal(character))
	end
	if not spec or not weapon or not direction or not muzzle or not head then
		return
	end
	local player = Players:GetPlayerFromCharacter(character)
	local owner = player and player.UserId
	Contact.muzzle(spec, owner, muzzle, direction)
	if weapon.Speed then
		return
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	params.IgnoreWater = true
	if weapon.Flame then
		local hit, endpoint = WeaponPath.cast(head.Position, direction, weapon, params)
		Contact.flame(owner, muzzle.Position, endpoint, weapon.Spread)
		Contact.impact(spec, owner, hit)
	else
		local shot = character:GetAttribute("WeaponShots")
		for _, pellet in WeaponPath.pellets(direction, weapon, shot) do
			local hit, endpoint = WeaponPath.cast(head.Position, pellet, weapon, params)
			Contact.trace(spec, owner, muzzle.Position, endpoint)
			Contact.impact(spec, owner, hit)
		end
	end
end
