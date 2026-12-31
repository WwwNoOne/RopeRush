-- Reproductor común. Reutiliza voces, limita cuántas suenan y nunca interrumpe el juego:
-- un nombre desconocido o un audio sin cargar simplemente no suena.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Input = game:GetService("UserInputService")
local Config = require(game.ReplicatedStorage.Shared.Config.Sounds)
-- Grupo propio: el oyente que crea Roblox por defecto no duplica estos sonidos.
local GROUP = "Vaiven"
local FADE = 9 -- Rapidez con la que entran y salen los bucles.
local OWN = 4 -- Prioridad añadida a los sonidos del jugador local.
local SORT = 0.12 -- Segundos entre dos repartos de voces de los bucles.
local STACK = 0.3 -- Segundos en los que dos repeticiones cuentan como seguidas.
local limits = if Input.TouchEnabled then Config.Mobile else Config.Desktop
local Mixer = {}

local folder = Instance.new("Folder")
folder.Name = "Mixer"
folder.Parent = SoundService

local function wire(from, to)
	local item = Instance.new("Wire")
	item.SourceInstance = from
	item.TargetInstance = to
	item.Parent = from
end

local listener = Instance.new("AudioListener")
listener.AudioInteractionGroup = GROUP
listener.Parent = workspace.CurrentCamera
local limiter = Instance.new("AudioLimiter")
limiter.MaxLevel = Config.Ceiling
limiter.Parent = folder
local output = Instance.new("AudioDeviceOutput")
output.Parent = folder
wire(listener, limiter)
wire(limiter, output)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	if workspace.CurrentCamera then
		listener.Parent = workspace.CurrentCamera
	end
end)

----------------------------------------------------------------------
-- Voces
----------------------------------------------------------------------
local bank = {} -- nombre -> una lista de voces por variante
local lastPlayed = {}
local stacked = {} -- nombre -> repeticiones seguidas

local function createVoice(name, id)
	local spec = Config.Sounds[name]
	local player = Instance.new("AudioPlayer")
	player.Name = name
	player.Asset = "rbxassetid://" .. id
	player.Looping = spec.Loop == true
	if spec.Trim then
		player.PlaybackRegion = spec.Trim
	end
	player.Parent = folder
	local voice = { player = player, score = 0, started = 0, spec = spec }
	if spec.Flat then
		wire(player, limiter)
		return voice
	end
	local point = Instance.new("Attachment")
	point.Name = name
	point.Parent = workspace.Terrain
	local emitter = Instance.new("AudioEmitter")
	emitter.AudioInteractionGroup = GROUP
	emitter.DistanceAttenuationMode = Enum.DistanceAttenuationMode.InverseTapered
	emitter.DistanceAttenuationBounds = NumberRange.new(spec.Range[1], spec.Range[2])
	emitter.Parent = point
	wire(player, emitter)
	voice.point = point
	return voice
end

-- La primera voz de cada variante se crea al entrar para que el audio ya esté cargado.
for name, spec in Config.Sounds do
	bank[name] = {}
	for i, id in spec.Ids do
		bank[name][i] = { createVoice(name, id) }
	end
end

local function place(target)
	if typeof(target) == "Vector3" then
		return target
	elseif typeof(target) == "Instance" and target:IsDescendantOf(workspace) then
		return if target:IsA("Attachment") then target.WorldPosition else target.Position
	end
	return nil
end

local function distanceTo(position)
	return (workspace.CurrentCamera.CFrame.Position - position).Magnitude
end

local function weaker(a, b)
	return not b or a.score < b.score or (a.score == b.score and a.started < b.started)
end

-- Busca una voz libre. Si no queda, corta la menos importante o renuncia.
local function takeVoice(name, score)
	local spec = Config.Sounds[name]
	local variant = math.random(#spec.Ids)
	local list = bank[name][variant]
	local free, weakest
	for _, voice in list do
		if not voice.player.IsPlaying then
			free = free or voice
		elseif weaker(voice, weakest) then
			weakest = voice
		end
	end
	if not free and #list >= spec.Max then
		return weakest.score <= score + 0.5 and weakest or nil
	end
	local playing = 0
	weakest = nil
	for other, variants in bank do
		if not Config.Sounds[other].Loop then
			for _, voices in variants do
				for _, voice in voices do
					if voice.player.IsPlaying then
						playing += 1
						if weaker(voice, weakest) then
							weakest = voice
						end
					end
				end
			end
		end
	end
	if playing >= limits.Voices then
		if weakest.score > score then
			return nil
		end
		weakest.player:Stop()
	end
	if not free then
		if not list[1].player.IsReady then
			return nil
		end
		free = createVoice(name, spec.Ids[variant])
		table.insert(list, free)
	end
	return free
end

-- target: posición, pieza o Attachment. Se omite en los sonidos sin posición.
-- own: lo provoca el jugador local, así que tiene preferencia.
function Mixer.play(name, target, own, speed, volume)
	local spec = Config.Sounds[name]
	if not spec or spec.Loop then
		return
	end
	local position
	local score = (spec.Priority or 1) + (own and OWN or 0)
	if not spec.Flat then
		position = place(target)
		local distance = position and distanceTo(position)
		-- Lo propio no se descarta: tras un salto de posición la cámara tarda en llegar.
		if not distance or (distance >= spec.Range[2] and not own) then
			return
		end
		score -= 2 * math.min(1, distance / spec.Range[2])
	end
	local now = os.clock()
	if now - (lastPlayed[name] or -1) < (spec.Gap or 0.015) then
		return
	end
	local voice = takeVoice(name, score)
	if not voice then
		return
	end
	stacked[name] = if now - (lastPlayed[name] or -1) < STACK then (stacked[name] or 0) + 1 else 0
	lastPlayed[name] = now
	voice.score = score
	voice.started = now
	if voice.point then
		voice.point.WorldPosition = position
		voice.follow = typeof(target) == "Instance" and target or nil
	end
	local vary = 1 + (math.random() * 2 - 1) * (spec.Vary or 0)
	local player = voice.player
	player:Stop()
	player.PlaybackSpeed = (spec.Speed or 1) * (speed or 1) * vary
	player.Volume = spec.Volume * (volume or 1) * (spec.Stack or 1) ^ stacked[name] * Config.Volume
	player.TimePosition = spec.Trim and spec.Trim.Min or 0
	player:Play()
end

function Mixer.list(names, target, own)
	for _, name in names or {} do
		Mixer.play(name, target, own)
	end
end

----------------------------------------------------------------------
-- Bucles. Solo los más cercanos de cada tipo reciben una voz.
----------------------------------------------------------------------
local loops = {}

-- Devuelve un control: gain y speed se pueden cambiar en cualquier momento.
function Mixer.loop(name, target, gain)
	local handle = { name = name, target = target, gain = gain or 1, speed = 1 }
	if Config.Sounds[name] and Config.Sounds[name].Loop then
		loops[handle] = true
	end
	return handle
end

function Mixer.stop(handle)
	handle.ending = true
end

local function releaseVoice(handle)
	if handle.voice then
		handle.voice.player:Stop()
		handle.voice.handle = nil
		handle.voice = nil
	end
end

local function giveVoice(handle)
	local spec = Config.Sounds[handle.name]
	local list = bank[handle.name][1]
	for _, voice in list do
		if not voice.handle then
			handle.voice = voice
		end
	end
	if not handle.voice and #list < spec.Max then
		handle.voice = createVoice(handle.name, spec.Ids[1])
		table.insert(list, handle.voice)
	end
	local voice = handle.voice
	if voice then
		voice.handle = handle
		handle.level = 0
		voice.player.Volume = 0
		voice.player.TimePosition = spec.Trim and spec.Trim.Min or 0
		voice.player:Play()
	end
end

local function assign()
	local groups = {}
	for handle in loops do
		local spec = Config.Sounds[handle.name]
		local position = not spec.Flat and place(handle.target)
		handle.position = position or handle.position
		handle.distance = if spec.Flat
			then 0
			elseif handle.position then distanceTo(handle.position)
			else math.huge
		handle.audible = not handle.ending
			and handle.gain > 0.01
			and (spec.Flat or handle.distance < spec.Range[2])
		if handle.audible then
			groups[handle.name] = groups[handle.name] or {}
			table.insert(groups[handle.name], handle)
		end
	end
	for name, list in groups do
		table.sort(list, function(a, b)
			return a.distance < b.distance
		end)
		for i, handle in list do
			if i > Config.Sounds[name].Max then
				handle.audible = false
			elseif not handle.voice then
				giveVoice(handle)
			end
		end
	end
end

local sorted = 0
RunService.RenderStepped:Connect(function(dt)
	sorted += dt
	if sorted >= SORT then
		sorted = 0
		assign()
	end
	local alpha = 1 - math.exp(-dt * FADE)
	for handle in loops do
		local voice = handle.voice
		if voice then
			local spec = voice.spec
			local goal = if handle.audible and not handle.ending then handle.gain else 0
			handle.level += (goal - handle.level) * alpha
			voice.player.Volume = handle.level * spec.Volume * Config.Volume
			voice.player.PlaybackSpeed = (spec.Speed or 1) * handle.speed
			if voice.point then
				voice.point.WorldPosition = place(handle.target) or handle.position
			end
			if goal == 0 and handle.level < 0.01 then
				releaseVoice(handle)
			end
		end
		if handle.ending and not handle.voice then
			loops[handle] = nil
		end
	end
	for _, variants in bank do
		for _, list in variants do
			for _, voice in list do
				if voice.follow and voice.player.IsPlaying then
					voice.point.WorldPosition = place(voice.follow) or voice.point.WorldPosition
				end
			end
		end
	end
end)

-- Conecta un reproductor ajeno, como la música, a la salida con limitador.
function Mixer.attach(audioPlayer)
	audioPlayer.Parent = folder
	wire(audioPlayer, limiter)
end

function Mixer.isLocal(character)
	return character ~= nil and character == Players.LocalPlayer.Character
end

return Mixer
