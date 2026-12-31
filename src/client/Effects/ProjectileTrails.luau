-- Portador independiente del proyectil. Sobrevive al impacto para dejar que
-- los segmentos ya trazados y las bocanadas se desvanezcan por sí solos.
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Effects)
local Pool = require(script.Parent.EffectPool)
local pending = {}
local folder = Instance.new("Folder")
folder.Name = "ProjectileTrails"

local function create(profile)
	local part = Instance.new("Part")
	part.Name = "Exhaust"
	part.Size = Vector3.one * 0.1
	part.Anchored = true
	part.Transparency = 1
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	local trail = Instance.new("Trail")
	trail.Enabled = false
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position = Vector3.yAxis * profile.Width * 0.5
	b.Position = -a.Position
	a.Parent = part
	b.Parent = part
	trail.Attachment0 = a
	trail.Attachment1 = b
	trail.Lifetime = profile.Lifetime
	trail.Color = profile.Color
	trail.FaceCamera = true
	trail.Transparency = profile.Transparency
	trail.WidthScale = profile.WidthScale
	trail.LightInfluence = 0
	trail.LightEmission = 0.15
	trail.MinLength = 0.1
	trail.Parent = part
	local smoke = profile.Smoke and Pool.emitter(part, "Smoke", profile.Smoke)
	part.Parent = folder
	return { part = part, trail = trail, smoke = smoke }
end

local function reset(slot)
	slot.trail.Enabled = false
	slot.trail:Clear()
	if slot.smoke then
		Pool.expire(slot.smoke, os.clock(), true)
	end
	if slot.state then
		slot.state.slot = nil
		slot.state.skipped = true
	end
	slot.state = nil
	slot.stopped = nil
end
local pool = Pool.new(Pool.limits.TrailSlots, create, reset)

-- No se borra el registro con Removed. Una corrección puede reanudar el vuelo.
local function track(item)
	local spec = Config.Weapons[item:GetAttribute("Weapon")]
	local profile = spec and Config.Trails[spec.Trail]
	if profile then
		pending[item] = { profile = profile, owner = item:GetAttribute("Owner") }
	end
end

local function update(slot, now, dt)
	local smoke = slot.smoke
	if smoke then
		Pool.expire(smoke, now, false)
	end
	if slot.stopped then
		return now - slot.stopped < slot.profile.Lifetime or (smoke and smoke.live > 0)
	end
	local state = slot.state
	if smoke and state.tier < 3 then
		slot.credit += dt * slot.profile.SmokeRate * (if state.tier == 1 then 1 else 0.4)
		if slot.credit >= 1 then
			Pool.emit(smoke, now, 1, slot.priority)
			slot.credit %= 1
		end
	end
	return true
end

local function step(dt)
	local now = os.clock()
	for item, state in pending do
		local slot = state.slot
		if not item.Parent or item:GetAttribute("Removed") then
			if slot then
				slot.trail.Enabled = false
				slot.stopped = now
				slot.state = nil
				state.slot = nil
			end
			if not item.Parent then
				pending[item] = nil
			end
			state.skipped = nil
		elseif not state.skipped then
			local cf = item.CFrame * CFrame.new(0, 0, state.profile.Tail)
			local tier, priority = Pool.detail(state.owner, item.Position, 0)
			state.tier = tier
			if not slot then
				slot = pool:take(state.profile, priority, now)
				if not slot then
					continue
				end
				slot.state = state
				slot.credit = 0
				slot.part.CFrame = cf
				slot.trail.Enabled = true
				state.slot = slot
			else
				slot.priority = priority
				slot.part.CFrame = cf
			end
		end
	end
	pool:step(now, dt, update)
end

return function()
	folder.Parent = workspace
	local projectiles = workspace:WaitForChild("Projectiles")
	projectiles.ChildAdded:Connect(track)
	for _, item in projectiles:GetChildren() do
		track(item)
	end
	RunService:BindToRenderStep("ProjectileTrails", Enum.RenderPriority.Camera.Value + 1, step)
end
