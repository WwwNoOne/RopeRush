local Config = require(script.Parent.Parent.Config.Combat)
local Rockets = require(script.Parent.Rockets)
local AirAim = Config.AirAim
local Combat = {}
Combat.Actions = {
	{ Name = "WeaponFire", Type = Enum.InputActionType.Bool, Keys = Config.Controls.Fire },
	{
		Name = "WeaponDirection",
		Type = Enum.InputActionType.Direction3D,
		Keys = {},
		Scriptable = true,
	},
}

-- Marca el fin una sola vez para que las cancelaciones no prolonguen la espera.
function Combat.endAim(root)
	local character = root.Parent
	if character:GetAttribute("AirAimUntil") then
		character:SetAttribute("AirAimUntil", nil)
		character:SetAttribute("AirAimReady", time() + AirAim.Cooldown)
	end
end

-- Solo compensa la gravedad del paso actual. Al salir no queda ninguna fuerza.
function Combat.aimVelocity(velocity, dt)
	return velocity + Vector3.yAxis * (workspace.Gravity * (1 - AirAim.GravityScale) * dt)
end

-- El servidor y la predicción local consumen la misma entrada antes del movimiento.
-- La dirección es una sugerencia. Ninguna entrada incluye daño, víctima u origen.
function Combat.SimulatePlayer(player, humanoid, root, context)
	local character = root.Parent
	local fire = context:FindFirstChild("WeaponFire")
	local sight = context:FindFirstChild("WeaponDirection")
	local hook = context:FindFirstChild("RushHook")
	if not fire or not sight or not hook then
		character:SetAttribute("WeaponPrepared", nil)
		Combat.endAim(root)
		return
	end
	-- Una pulsación prepara el tiro. Soltar confirma la última dirección válida.
	local down = fire:GetState()
	local previous = character:GetAttribute("WeaponFireDown")
	local pressed = down and previous == false
	if previous ~= down then
		character:SetAttribute("WeaponFireDown", down)
	end
	local direction = sight:GetState()
	local weaponId = character:GetAttribute("WeaponId")
	local weapon = Config.Weapons[weaponId]
	local prepared = character:GetAttribute("WeaponPrepared")
	local state = humanoid:GetState()
	local enabled = weapon
		and humanoid.Health > 0
		and not humanoid.Sit
		and not root.Anchored
		and state ~= Enum.HumanoidStateType.Dead
		and math.abs(direction.Magnitude - 1) < 0.01
	if not enabled or (prepared and prepared ~= weaponId) then
		character:SetAttribute("WeaponPrepared", nil)
		Combat.endAim(root)
		return
	end

	local now = time()
	local released = not down and previous and prepared == weaponId
	if pressed then
		character:SetAttribute("WeaponPrepared", weaponId)
	elseif released then
		character:SetAttribute("WeaponPrepared", nil)
	end
	local fired = released and now >= (character:GetAttribute("WeaponNextFire") or 0)
	if fired then
		character:SetAttribute("WeaponNextFire", now + weapon.FireInterval)
		character:SetAttribute("WeaponShotDirection", direction.Unit)
		character:SetAttribute("WeaponShotAt", now)
		if weapon.Speed then
			Rockets.launch(player, character, root, weaponId, direction.Unit)
		end
	end

	local activeUntil = character:GetAttribute("AirAimUntil")
	local airborne = humanoid.FloorMaterial == Enum.Material.Air
		and (state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping)
	if released or not airborne or hook:GetState() or humanoid:GetAttribute("WallContact") then
		Combat.endAim(root)
	elseif activeUntil then
		if now + 0.00001 >= activeUntil then
			Combat.endAim(root)
		end
	elseif pressed and now >= (character:GetAttribute("AirAimReady") or 0) then
		character:SetAttribute("AirAimUntil", now + AirAim.Duration)
	end
end

return Combat
