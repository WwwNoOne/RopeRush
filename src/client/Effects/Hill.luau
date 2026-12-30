-- Tiñe la colina con el color de quien la controla. El cambio solo es visual.
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Config = require(game.ReplicatedStorage.Shared.Config.Round)
-- El cian del mapa se confunde con el equipo Azul, así que libre se ve blanca.
local FREE = Color3.fromRGB(240, 244, 255)
local CONTESTED = Color3.fromRGB(255, 185, 69)
local fade = TweenInfo.new(0.25)

return function()
	local state = game.ReplicatedStorage:WaitForChild("RoundState")
	local function paint(zone)
		local owner = state:GetAttribute("Hill")
		local team = Config.Teams[owner]
		local color = team and team.Color or owner == "Contested" and CONTESTED or FREE
		TweenService:Create(zone, fade, { Color = color }):Play()
	end
	local function paintAll()
		for _, zone in CollectionService:GetTagged("HillZone") do
			paint(zone)
		end
	end
	state:GetAttributeChangedSignal("Hill"):Connect(paintAll)
	-- La zona puede llegar después por la transmisión del mapa.
	CollectionService:GetInstanceAddedSignal("HillZone"):Connect(paint)
	paintAll()
end
