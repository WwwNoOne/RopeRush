-- Ejecutar una sola vez en Server durante Play local, antes de vfx-bench.
-- El banco solo dispara avisos visuales al propio cliente. Termina al cerrar Play.
local rs = game:GetService("RunService")
assert(rs:IsStudio() and rs:IsServer())
local storage = game:GetService("ReplicatedStorage")
if not storage:FindFirstChild("EnsayoMisil") then
	local relay = Instance.new("RemoteEvent")
	relay.Name = "EnsayoMisil"
	relay.OnServerEvent:Connect(function(player, shot, position, normal, weapon)
		storage.ExplosionEffect:FireClient(
			player,
			player.UserId,
			shot,
			weapon or "Rocket",
			position,
			normal
		)
	end)
	relay.Parent = storage
end
return true
