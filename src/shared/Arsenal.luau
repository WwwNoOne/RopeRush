-- Armas que lleva un personaje: la equipada y la del último paquete.
-- En la zona de pruebas: todas, sin límite de munición.
local Config = require(script.Parent.Config.Combat)
local Starter = require(script.Parent.Config.Inventory).Starter
local Arsenal = {}

-- Armas que el jugador puede equipar. La tienda añadirá aquí las compradas.
function Arsenal.owned(_player, weaponId)
	return table.find(Starter, weaponId) ~= nil
end

-- Arma equipada en el inventario. Nunca se gasta.
function Arsenal.base(character)
	return character:GetAttribute("WeaponBase") or Starter[1]
end

function Arsenal.slots(character)
	if character:GetAttribute("WeaponAll") then
		return Config.Loadout
	end
	return { Arsenal.base(character), character:GetAttribute("WeaponBox") }
end

-- Munición restante del arma, o nil si es ilimitada.
function Arsenal.ammo(character, weaponId)
	if weaponId == character:GetAttribute("WeaponBox") then
		return character:GetAttribute("WeaponAmmo")
	end
	return nil
end

return Arsenal
