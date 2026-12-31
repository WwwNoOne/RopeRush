-- Música de fondo durante la partida. Las pistas se encadenan en orden aleatorio, sin repetir
-- la última, y cada jugador oye su propia mezcla.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Sounds)
local Mixer = require(script.Parent.Mixer)
local PATIENCE = 10 -- Segundos que se espera a una pista antes de pasar a la siguiente.
local PREVIEW = 10 -- Duración de la escucha desde el panel de Studio.
local settings = Config.Music
local player = Players.LocalPlayer
local Music = {}

local voices = {} -- índice -> AudioPlayer, creado la primera vez que hace falta
local order = {}
local current
local waiting = 0
local level = 0
local previewUntil = 0

local function load(index)
	if voices[index] then
		return
	end
	local track = settings.Tracks[index]
	local voice = Instance.new("AudioPlayer")
	voice.Name = track.Name
	voice.Asset = "rbxassetid://" .. track.Id
	voice.Volume = 0
	Mixer.attach(voice)
	voice.Ended:Connect(function()
		if current == index then
			Music.advance()
		end
	end)
	voices[index] = voice
end

-- Deja lista otra pista. Sin argumento, la siguiente del orden aleatorio.
function Music.advance(index)
	if current then
		voices[current]:Stop()
	end
	if not index then
		if #order == 0 then
			for i in settings.Tracks do
				table.insert(order, math.random(#order + 1), i)
			end
			if order[#order] == current and #order > 1 then
				order[1], order[#order] = order[#order], order[1]
			end
		end
		index = table.remove(order)
	end
	current = index
	waiting = 0
	load(index)
	voices[index].TimePosition = 0
end

function Music.preview(index)
	Music.advance(index)
	level = 0
	previewUntil = os.clock() + PREVIEW
end

function Music.start()
	if #settings.Tracks == 0 then
		return
	end
	local state = game.ReplicatedStorage:WaitForChild("RoundState")
	Music.advance()
	RunService.Heartbeat:Connect(function(dt)
		local wanted = os.clock() < previewUntil
			or (player:GetAttribute("Joined") and state:GetAttribute("Phase") == "Playing")
		local step = dt / (if wanted then settings.FadeIn else settings.FadeOut)
		local voice = voices[current]
		if wanted and not voice.IsPlaying then
			if voice.IsReady then
				voice:Play()
			else
				waiting += dt
				if waiting > PATIENCE then
					Music.advance()
				end
				return
			end
		end
		level = math.clamp(level + (if wanted then step else -step), 0, 1)
		voice.Volume = level * settings.Tracks[current].Volume * settings.Volume
		if level == 0 and voice.IsPlaying then
			Music.advance()
		end
	end)
end

return Music
