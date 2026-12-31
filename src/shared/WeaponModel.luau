-- Modelos en la mano. El servidor los crea todos y aquí solo se muestra el equipado.
local Config = require(script.Parent.Config.Combat)
local WeaponModel = {}
-- Solo el cliente vincula bocas visuales. El disparo autoritativo usa su propio origen.
WeaponModel.visual = setmetatable({}, { __mode = "k" })

function WeaponModel.hand(character)
	return character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
end

-- Punto de salida visible del arma equipada, o la mano si todavía no ha cargado.
function WeaponModel.muzzle(character)
	local visual = WeaponModel.visual[character]
	if visual and visual.id == character:GetAttribute("WeaponId") then
		return visual
	end
	local hand = WeaponModel.hand(character)
	local body = hand and hand:FindFirstChild(character:GetAttribute("WeaponId") or "")
	return body and body:FindFirstChild("Muzzle") or hand
end

-- Llamar fuera de la simulación: cambia la apariencia.
function WeaponModel.show(character)
	local hand = WeaponModel.hand(character)
	local current = character:GetAttribute("WeaponId")
	for _, id in Config.Loadout do
		local body = hand and hand:FindFirstChild(id)
		if body then
			local transparency = id == current and 0 or 1
			body.Transparency = transparency
			for _, part in body:GetChildren() do
				if part:IsA("BasePart") then
					part.Transparency = transparency
				end
			end
		end
	end
end

return WeaponModel
