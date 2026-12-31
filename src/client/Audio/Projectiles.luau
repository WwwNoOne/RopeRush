-- Rebotes, mechas y avisos de las minas, a partir de lo que publican los proyectiles.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Combat = require(game.ReplicatedStorage.Shared.Config.Combat)
local Mixer = require(script.Parent.Mixer)
local KNOCK = 12 -- Studs/s. Cambio de velocidad que ya suena a golpe.
local TICKS = 1 -- Las mechas más cortas no hacen tictac.

local function own(item)
	return item:GetAttribute("Owner") == Players.LocalPlayer.UserId
end

local function bounced(item, state)
	local left = item:GetAttribute("Bounces")
	if left then
		if state.bounces and left < state.bounces then
			Mixer.play("Bounce", item.Position, own(item), 1.2)
		end
		state.bounces = left
		return
	end
	local velocity = item:GetAttribute("Velocity")
	if velocity and state.velocity then
		-- La gravedad solo resta altura. Lo demás viene de un choque.
		local change = velocity - state.velocity
		local knock = Vector3.new(change.X, math.max(0, change.Y), change.Z).Magnitude
		if knock > KNOCK then
			Mixer.play("Bounce", item.Position, own(item), 1, math.clamp(knock / 70, 0.35, 1))
		end
	end
	state.velocity = velocity
end

-- El tictac se acelera y sube de tono hasta la explosión.
local function fuse(item, state, weapon)
	local left = item:GetAttribute("ExplodeAt") - time()
	if left > 0 and time() >= (state.nextTick or 0) then
		state.nextTick = time() + math.clamp(left * 0.22, 0.08, 0.45)
		Mixer.play(
			"FuseTick",
			item.Position,
			own(item),
			1.35 - 0.35 * math.min(1, left / weapon.Fuse)
		)
	end
end

local function mine(item, state)
	local armAt = item:GetAttribute("ArmAt")
	if not armAt then
		state.stuck, state.armed = nil, nil
		return
	end
	if not state.stuck then
		state.stuck = true
		Mixer.play("MineStick", item.Position, own(item))
	elseif not state.armed and time() >= armAt then
		state.armed = true
		Mixer.play("MineArm", item.Position, own(item))
	end
	if item:GetAttribute("ExplodeAt") and not state.alert then
		state.alert = true
		Mixer.play("MineAlert", item.Position, own(item))
	end
end

return function()
	local folder = workspace:WaitForChild("Projectiles")
	local states = {}
	folder.ChildRemoved:Connect(function(item)
		states[item] = nil
	end)
	-- Las minas que ya estaban puestas al entrar no suenan.
	for _, item in folder:GetChildren() do
		local placed = item:GetAttribute("ArmAt") ~= nil
		states[item] = { stuck = placed, armed = placed }
	end
	RunService.RenderStepped:Connect(function()
		for _, item in folder:GetChildren() do
			local weapon = Combat.Weapons[item:GetAttribute("Weapon")]
			if not weapon or item:GetAttribute("Removed") then
				continue
			end
			local state = states[item]
			if not state then
				state = {}
				states[item] = state
			end
			if weapon.Mine then
				mine(item, state)
			elseif weapon.Fuse or weapon.Bounces then
				bounced(item, state)
				if weapon.Fuse and weapon.Fuse >= TICKS and item:GetAttribute("ExplodeAt") then
					fuse(item, state, weapon)
				end
			end
		end
	end)
end
