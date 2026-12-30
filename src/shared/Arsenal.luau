-- Armas que lleva un personaje. En la partida: la básica y la del último paquete.
-- Fuera de ella: todas, sin límite de munición, para probarlas.
local Config = require(script.Parent.Config.Combat)
local Arsenal = {}

function Arsenal.slots(character)
	if not character:GetAttribute("WeaponMatch") then
		return Config.Loadout
	end
	return { Config.Loadout[1], character:GetAttribute("WeaponBox") }
end

-- Munición restante del arma, o nil si es ilimitada.
function Arsenal.ammo(character, weaponId)
	if weaponId == character:GetAttribute("WeaponBox") then
		return character:GetAttribute("WeaponAmmo")
	end
	return nil
end

return Arsenal
