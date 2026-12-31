-- Zonas de fuego, ácido y gas, paquetes, colina y ronda.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game.ReplicatedStorage.Shared
local Combat = require(Shared.Config.Combat)
local Config = require(Shared.Config.Sounds)
local Round = require(Shared.Config.Round)
local Mixer = require(script.Parent.Mixer)
local player = Players.LocalPlayer

local function zones()
	local folder = workspace:WaitForChild("Zones")
	local active = {}
	local function add(part, silent)
		local weapon = Combat.Weapons[part:GetAttribute("Weapon")]
		local sounds = weapon and weapon.Zone and Config.Zones[weapon.Zone.Kind]
		if not sounds or active[part] then
			return
		end
		if sounds.Start and not silent then
			Mixer.play(sounds.Start, part.Position)
		end
		active[part] = Mixer.loop(sounds.Loop, part)
	end
	folder.ChildAdded:Connect(add)
	folder.ChildRemoved:Connect(function(part)
		if active[part] then
			Mixer.stop(active[part])
			active[part] = nil
		end
	end)
	for _, part in folder:GetChildren() do
		add(part, true)
	end
end

local function pickups()
	CollectionService:GetInstanceAddedSignal("Pickup"):Connect(function(marker)
		if marker:IsDescendantOf(workspace) then
			Mixer.play("PickupSpawn", marker.Position)
		end
	end)
end

local function round()
	local state = game.ReplicatedStorage:WaitForChild("RoundState")
	local function team()
		for key, info in Round.Teams do
			if player.Team and player.Team.Name == info.Name then
				return key
			end
		end
		return nil
	end
	state:GetAttributeChangedSignal("Hill"):Connect(function()
		local owner = state:GetAttribute("Hill")
		local mine = team()
		if not mine or state:GetAttribute("Phase") ~= "Playing" then
			return
		elseif owner == "Contested" then
			Mixer.play("HillContest", nil, true)
		elseif owner == mine then
			Mixer.play("HillTake", nil, true)
		elseif Round.Teams[owner] then
			Mixer.play("HillLose", nil, true)
		end
	end)
	for key in Round.Teams do
		state:GetAttributeChangedSignal(key):Connect(function()
			local points = state:GetAttribute(key) or 0
			if key == team() and points > 0 and points % Config.PointEvery == 0 then
				Mixer.play("HillPoint", nil, true, 1 + 0.4 * points / Round.Goal)
			end
		end)
	end
	state:GetAttributeChangedSignal("Phase"):Connect(function()
		local phase = state:GetAttribute("Phase")
		if not player:GetAttribute("Joined") then
			return
		elseif phase == "Playing" then
			Mixer.play("Go", nil, true)
		elseif phase == "Results" then
			local winner = state:GetAttribute("Winner")
			local lost = Round.Teams[winner] and winner ~= team()
			Mixer.play(
				if lost then "Lose" elseif winner == "Draw" then "Point" else "Win",
				nil,
				true
			)
		end
	end)
	player:GetAttributeChangedSignal("Joined"):Connect(function()
		if player:GetAttribute("Joined") then
			Mixer.play("Point", nil, true)
		end
	end)
	local shown
	RunService.Heartbeat:Connect(function()
		local phase = state:GetAttribute("Phase")
		local from = if phase == "Countdown"
			then Config.CountdownFrom
			elseif phase == "Playing" then Config.LastSeconds
			else 0
		local left = math.ceil((state:GetAttribute("EndsAt") or 0) - workspace:GetServerTimeNow())
		if left ~= shown then
			shown = left
			if player:GetAttribute("Joined") and left > 0 and left <= from then
				Mixer.play("Tick", nil, true, 1 + 0.35 * (1 - left / from))
			end
		end
	end)
end

return function()
	task.spawn(zones)
	task.spawn(round)
	pickups()
end
