local Config = require(script.Parent.Parent.Config.Combat)
local AirAim = Config.AirAim
local Combat = {}
Combat.Actions = {
	{ Name = "WeaponAim", Type = Enum.InputActionType.Bool, Keys = Config.Controls.Aim },
	{ Name = "WeaponFire", Type = Enum.InputActionType.Bool, Keys = Config.Controls.Fire },
	{
		Name = "WeaponDirection",
		Type = Enum.InputActionType.Direction3D,
		Keys = {},
		Scriptable = true,
	},
}

-- Registra los flancos incluso durante el enfriamiento o con el cursor libre.
-- Mantener un botón pulsado nunca crea una segunda activación.
local function justPressed(root, attribute, down)
	local previous = root:GetAttribute(attribute)
	if previous == nil or previous ~= down then
		root:SetAttribute(attribute, down)
	end
	return down and previous == false
end

-- Marca el fin una sola vez para que las cancelaciones no prolonguen la espera.
function Combat.endAim(root)
	if root:GetAttribute("AirAimUntil") then
		root:SetAttribute("AirAimUntil", nil)
		root:SetAttribute("AirAimReady", time() + AirAim.Cooldown)
	end
end

-- Solo compensa la gravedad del paso actual. Al salir no queda ninguna fuerza.
function Combat.aimVelocity(velocity, dt)
	return velocity + Vector3.yAxis * (workspace.Gravity * (1 - AirAim.GravityScale) * dt)
end

-- El servidor y la predicción local consumen la misma entrada antes del movimiento.
-- La dirección es una sugerencia. Ninguna entrada incluye daño, víctima u origen.
function Combat.SimulatePlayer(_, humanoid, root, context)
	local aim = context:FindFirstChild("WeaponAim")
	local fire = context:FindFirstChild("WeaponFire")
	local sight = context:FindFirstChild("WeaponDirection")
	local hook = context:FindFirstChild("RushHook")
	if not aim or not fire or not sight or not hook then
		Combat.endAim(root)
		return
	end
	local aimPressed = justPressed(root, "WeaponAimDown", aim:GetState())
	local firePressed = justPressed(root, "WeaponFireDown", fire:GetState())
	local direction = sight:GetState()
	local weapon = Config.Weapons[root:GetAttribute("WeaponId")]
	local state = humanoid:GetState()
	local enabled = weapon
		and humanoid.Health > 0
		and not humanoid.Sit
		and not root.Anchored
		and state ~= Enum.HumanoidStateType.Dead
		and math.abs(direction.Magnitude - 1) < 0.01
	if not enabled then
		Combat.endAim(root)
		return
	end

	local now = time()
	local fired = firePressed and now >= (root:GetAttribute("WeaponNextFire") or 0)
	if fired then
		root:SetAttribute("WeaponNextFire", now + weapon.FireInterval)
		root:SetAttribute("WeaponShotDirection", direction.Unit)
		root:SetAttribute("WeaponShotAt", now)
	end

	local activeUntil = root:GetAttribute("AirAimUntil")
	local airborne = humanoid.FloorMaterial == Enum.Material.Air
		and (state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping)
	if fired or not airborne or hook:GetState() or root:GetAttribute("WallContact") then
		Combat.endAim(root)
	elseif activeUntil then
		if now + 0.00001 >= activeUntil then
			Combat.endAim(root)
		end
	elseif aimPressed and now >= (root:GetAttribute("AirAimReady") or 0) then
		root:SetAttribute("AirAimUntil", now + AirAim.Duration)
	end
end

return Combat
