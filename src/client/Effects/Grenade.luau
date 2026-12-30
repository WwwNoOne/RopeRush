-- Luces de granadas y minas. Solo cambia su aspecto local.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Combat = require(game.ReplicatedStorage.Shared.Config.Combat)
local WeaponPath = require(game.ReplicatedStorage.Shared.WeaponPath)
local alert = Color3.fromRGB(255, 70, 50)
local safe = Color3.fromRGB(80, 230, 130)
local calm = {
	Grenade = Color3.fromRGB(74, 112, 66),
	Cluster = Color3.fromRGB(120, 78, 150),
	Chiquita = Color3.fromRGB(240, 205, 60),
	Napalm = Color3.fromRGB(190, 60, 40),
	Gas = Color3.fromRGB(96, 128, 62),
	Dynamite = Color3.fromRGB(200, 50, 45),
	Mine = Color3.fromRGB(58, 62, 74),
	FloatMine = Color3.fromRGB(58, 62, 74),
}

local function light(item, color)
	item.Color = color or calm[item:GetAttribute("Weapon")] or item.Color
	item.Material = color and Enum.Material.Neon or Enum.Material.SmoothPlastic
end

-- La granada parpadea cada vez más deprisa hasta explotar.
local function blink(item)
	local left = math.max(0, item:GetAttribute("ExplodeAt") - time())
	light(item, (left < 0.25 or math.sin(28 / (left + 0.35)) > 0.35) and alert or nil)
end

-- La mina armada parpadea despacio: verde si no te afecta, roja si te hará daño.
local function pulse(item)
	local armed = time() >= item:GetAttribute("ArmAt")
	if item:GetAttribute("ExplodeAt") then
		light(item, alert)
	elseif not armed or time() % 0.9 > 0.35 then
		light(item, nil)
	else
		local owner = Players:GetPlayerByUserId(item:GetAttribute("Owner"))
		local me = Players.LocalPlayer
		local weapon = Combat.Weapons[item:GetAttribute("Weapon")]
		local enemy = owner ~= me and WeaponPath.hostile(owner, me, weapon)
		light(item, enemy and alert or safe)
	end
end

return function()
	local folder = workspace:WaitForChild("Projectiles")
	RunService.RenderStepped:Connect(function()
		for _, item in folder:GetChildren() do
			if item:GetAttribute("ArmAt") then
				pulse(item)
			elseif item:GetAttribute("ExplodeAt") then
				blink(item)
			end
		end
	end)
end
