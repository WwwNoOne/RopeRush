local Config = require(script.Parent.Parent.Config.Combat)
local Projectiles = require(script.Parent.Projectiles)
local Arsenal = require(script.Parent.Parent.Arsenal)
local AirAim = Config.AirAim
-- Sin este margen, un redondeo retrasa cada bala un paso y baja la cadencia.
local ROUNDING = 0.001
local Combat = {}
Combat.Actions = {
	{ Name = "WeaponFire", Type = Enum.InputActionType.Bool, Keys = Config.Controls.Fire },
	{
		Name = "WeaponDirection",
		Type = Enum.InputActionType.Direction3D,
		Keys = {},
		Scriptable = true,
	},
	{ Name = "WeaponNext", Type = Enum.InputActionType.Bool, Keys = Config.Controls.NextWeapon },
}
for index in Config.Loadout do
	table.insert(Combat.Actions, {
		Name = "WeaponSlot" .. index,
		Type = Enum.InputActionType.Bool,
		Keys = { Config.Controls.Slots[index] },
	})
end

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

-- Tira el arma del paquete al vaciarse. Espera a la recarga: el servidor resuelve el
-- último disparo con el arma que sigue en la mano.
local function discard(character)
	local box = character:GetAttribute("WeaponBox")
	if
		not box
		or (character:GetAttribute("WeaponAmmo") or 0) > 0
		or time() < (character:GetAttribute("WeaponNextFire") or 0)
	then
		return
	end
	if character:GetAttribute("WeaponId") == box then
		character:SetAttribute("WeaponId", Arsenal.base(character))
	end
	character:SetAttribute("WeaponBox", nil)
	character:SetAttribute("WeaponAmmo", nil)
end

-- Cambia de arma una vez por pulsación. WeaponPick guarda la tecla del paso anterior.
local function switch(character, humanoid, context)
	local pick = 0
	local following = context:FindFirstChild("WeaponNext")
	if following and following:GetState() then
		pick = -1
	end
	for index in Config.Loadout do
		local slot = context:FindFirstChild("WeaponSlot" .. index)
		if slot and slot:GetState() then
			pick = index
			break
		end
	end
	if pick == (character:GetAttribute("WeaponPick") or 0) then
		return
	end
	character:SetAttribute("WeaponPick", pick)
	local slots = Arsenal.slots(character)
	local current = table.find(slots, character:GetAttribute("WeaponId"))
	if pick == 0 or not current or humanoid.Health <= 0 then
		return
	end
	local target = pick == -1 and current % #slots + 1 or pick
	if target ~= current and slots[target] then
		character:SetAttribute("WeaponId", slots[target])
		character:SetAttribute(
			"WeaponNextFire",
			math.max(character:GetAttribute("WeaponNextFire") or 0, time() + Config.SwitchDelay)
		)
	end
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
	discard(character)
	switch(character, humanoid, context)
	-- Una pulsación prepara el tiro. Soltar confirma la última dirección válida. Las
	-- armas automáticas disparan mientras se mantiene.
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
		character:SetAttribute("WeaponPreparedAt", now)
	elseif released then
		character:SetAttribute("WeaponPrepared", nil)
	end
	local trigger = released
	if weapon.Auto then
		trigger = down and character:GetAttribute("WeaponPrepared") == weaponId
	end
	local ammo = Arsenal.ammo(character, weaponId)
	local fired = trigger
		and now + ROUNDING >= (character:GetAttribute("WeaponNextFire") or 0)
		and now - (character:GetAttribute("WeaponPreparedAt") or now) >= (weapon.Steady or 0)
		and (ammo == nil or ammo > 0)
	if fired then
		if ammo then
			character:SetAttribute("WeaponAmmo", ammo - 1)
		end
		character:SetAttribute("WeaponNextFire", now + weapon.FireInterval)
		character:SetAttribute("WeaponShotDirection", direction.Unit)
		-- Distingue el disparo de un arma anterior si se cambia durante la recarga.
		character:SetAttribute("WeaponShotId", weaponId)
		character:SetAttribute("WeaponShotAt", now)
		character:SetAttribute("WeaponShots", (character:GetAttribute("WeaponShots") or 0) + 1)
		if weapon.Speed then
			Projectiles.launch(player, character, root, weaponId, direction.Unit)
		end
		if weapon.Recoil then
			Projectiles.shove(root, humanoid, -direction.Unit * weapon.Recoil)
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
