-- En Studio, ejecutar vfx-relay.luau en Server y este archivo en Client durante Play.
-- Ambos tiradores usan las mismas funciones visuales de disparo que el juego.
local player = game.Players.LocalPlayer
local showShot = require(player.PlayerScripts.Client.Effects.Shot)
local stats = game:GetService("Stats")
local rs = game:GetService("RunService")
assert(rs:IsStudio() and rs:IsClient() and not player:GetAttribute("EnsayoActivo"))
local impacts = game.ReplicatedStorage.EnsayoMisil
local camera = workspace.CurrentCamera
local before = camera.CFrame
local origin = Vector3.new(0, 500, 0)
local stage = Instance.new("Folder")
stage.Name = "EnsayoLocal"
stage.Parent = workspace
local function block(name, size, offset, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = origin + offset
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.Parent = parent
	return part
end
local wall = block("Muestra", Vector3.new(90, 60, 16), Vector3.new(0, 0, -8), stage)
wall.Color = Color3.fromRGB(69, 102, 147)
wall:AddTag("Destructible")
local shooters = {}
for _, side in { -1, 1 } do
	local model = Instance.new("Model")
	model.Parent = stage
	local head = block("Head", Vector3.one, Vector3.new(side * 14, -6, 24), model)
	local hand = block("RightHand", Vector3.one, head.Position - origin, model)
	hand.CanQuery = false
	hand.Transparency = 1
	head.CanQuery = false
	head.Transparency = 1
	model:SetAttribute("WeaponId", "Gatling")
	model:SetAttribute("WeaponShotDirection", (origin - head.Position).Unit)
	table.insert(shooters, model)
end
local prefix = tostring(os.clock())
local seq = 0
-- Misma secuencia para comparar familias con la versión anterior del cliente.
local sequence = {
	"Rocket",
	"Bazooka",
	"MiniRockets",
	"Cluster",
	"Banana",
	"Mine",
	"Dynamite",
	"Molotov",
	"Gas",
	"Acid",
}
local function blast()
	seq += 1
	impacts:FireServer(
		prefix .. "/" .. seq,
		origin + Vector3.new((seq % 5 - 2) * 8, seq % 2 == 1 and 3 or -3, 0),
		Vector3.zAxis,
		sequence[(seq - 1) % #sequence + 1]
	)
end
-- Stats.InstanceCount se actualiza despacio. Contar también las entradas al árbol
-- permite medir picos cortos de trazas y sonidos entre dos muestras de Stats.
local live, added, high = 0, 0, 0
local active = {}
local add = workspace.DescendantAdded:Connect(function(o)
	if
		o:IsDescendantOf(workspace.ExplosionEffects)
		or o:FindFirstAncestor("ShotEffects")
		or o:IsDescendantOf(stage)
	then
		active[o] = true
		added += 1
		live += 1
		high = math.max(high, live)
	end
end)
local remove = workspace.DescendantRemoving:Connect(function(o)
	if active[o] then
		active[o] = nil
		live -= 1
	end
end)
local function snapshot()
	return {
		instances = stats.InstanceCount,
		fx = #workspace.ExplosionEffects:GetDescendants(),
		shots = workspace:FindFirstChild("ShotEffects") and #workspace.ShotEffects:GetDescendants()
			or 0,
		live = live,
		memory = stats:GetTotalMemoryUsageMb(),
	}
end
-- Los disparos reutilizan sus dibujos: se cuentan los visibles, no los creados.
local function drawn()
	local count = 0
	for _, part in workspace.ShotEffects:GetChildren() do
		if part.Transparency < 1 then
			count += 1
		end
	end
	return count
end
local function run()
	added, high = 0, live
	local visible = 0
	local times = {}
	local result = { start = snapshot(), cpu = 0, gpu = 0 }
	local peak = result.start.instances
	local mem = result.start.memory
	local elapsed, frames, shots, hits = 0, 0, 0, 0
	repeat
		while hits < 10 and elapsed >= hits / 10 do
			blast()
			hits += 1
		end
		while shots < 15 and elapsed >= shots / 15 do
			shots += 1
			for _, model in shooters do
				model:SetAttribute("WeaponShots", shots)
				showShot(model)
			end
		end
		local dt = rs.RenderStepped:Wait()
		elapsed += dt
		frames += 1
		times[frames] = dt * 1000
		result.cpu += stats.RenderCPUFrameTime * 1000
		result.gpu += stats.RenderGPUFrameTime * 1000
		peak = math.max(peak, stats.InstanceCount)
		visible = math.max(visible, drawn())
		mem = math.max(mem, stats:GetTotalMemoryUsageMb())
	until elapsed >= 1 and shots == 15 and hits == 10
	table.sort(times)
	result.ms = 1000 * elapsed / frames
	result.p95 = times[math.ceil(frames * 0.95)]
	result.worst = times[frames]
	result.cpu /= frames
	result.gpu /= frames
	assert(visible >= 4, "Faltan fogonazos, trazas o impactos de las Gatling")
	result.visible = visible
	result.added = added
	result.high = high
	result.peak = peak
	result.mem = mem
	result.endLoad = snapshot()
	return result
end
player:SetAttribute("EnsayoActivo", true)
player:SetAttribute("Ensayo", nil)
task.spawn(function()
	local old = camera.CameraType
	local oldFov = camera.FieldOfView
	rs:BindToRenderStep("EncuadreEnsayo", 390, function()
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = 62
		camera.CFrame = CFrame.new(origin + Vector3.new(0, 0, 38))
	end)
	local ok, data = pcall(function()
		task.wait(0.6)
		local log = {
			cold = snapshot(),
			sequence = sequence,
			quality = tostring(settings().Rendering.QualityLevel),
			size = tostring(camera.ViewportSize),
			trials = {},
		}
		run()
		task.wait(3.3)
		for i = 1, 3 do
			log.trials[i] = run()
			task.wait(3.3)
		end
		log.before100 = snapshot()
		for _ = 1, 10 do
			for _ = 1, 10 do
				blast()
			end
			task.wait(0.1)
		end
		task.wait(6)
		log.after100 = snapshot()
		return game.HttpService:JSONEncode(log)
	end)
	rs:UnbindFromRenderStep("EncuadreEnsayo")
	camera.CameraType = old
	camera.FieldOfView = oldFov
	camera.CFrame = before
	add:Disconnect()
	remove:Disconnect()
	stage:Destroy()
	player:SetAttribute("EnsayoActivo", nil)
	player:SetAttribute("Ensayo", tostring(data))
	if not ok then
		warn(data)
	end
end)
return true
