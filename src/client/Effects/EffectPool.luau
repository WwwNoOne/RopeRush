-- Reserva local por perfil. Los límites se comparten entre perfiles de la misma clase.
local Config = require(game.ReplicatedStorage.Shared.Config.Effects)
local Players = game:GetService("Players")
local input = game:GetService("UserInputService")
local mobile = input.TouchEnabled
local Pool = {}
Pool.__index = Pool
Pool.limits = if mobile then Config.Mobile else Config.Desktop
local limits = Pool.limits
local particles = 0
local lights = 0

-- Reserva parte del presupuesto para tiros propios y amenazas próximas al personaje.
function Pool.detail(owner, position, radius)
	local player = Players.LocalPlayer
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local threat = root
		and (root.Position - position).Magnitude <= radius + Config.Detail.ThreatMargin
	local priority = owner == player.UserId or threat == true
	local distance = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
	local tier = if distance <= Config.Detail.Near or threat
		then 1
		elseif distance <= Config.Detail.Medium then 2
		else 3
	return tier, priority
end

function Pool.new(capacity, create, reset)
	return setmetatable(
		{ capacity = capacity, create = create, reset = reset, lists = {}, size = 0 },
		Pool
	)
end

local function discard(pool, list, index)
	local slot = table.remove(list, index)
	if slot.active then
		pool.reset(slot)
	end
	slot.part:Destroy()
	if slot.flash then
		slot.flash:Destroy()
	end
	pool.size -= 1
end

-- Una familia no debe ocupar todos los huecos al llegar un perfil distinto.
local function makeRoom(pool, priority, current)
	local victim, group, index
	for _, list in pool.lists do
		for i, slot in list do
			if not slot.active then
				discard(pool, list, i)
				return
			end
			if
				(priority or not slot.priority)
				and (
					not victim
					or (victim.priority and not slot.priority)
					or (victim.priority == slot.priority and slot.start < victim.start)
				)
			then
				victim, group, index = slot, list, i
			end
		end
	end
	if victim and group ~= current then
		discard(pool, group, index)
	end
end

-- Los moldes nunca cambian de perfil. Al llenar la reserva se recicla el más
-- antiguo de menor prioridad. Un efecto lejano no interrumpe una amenaza.
function Pool:take(profile, priority, now)
	local list = self.lists[profile]
	if not list then
		list = {}
		self.lists[profile] = list
	end
	local oldest
	for _, slot in list do
		if not slot.active then
			oldest = slot
			break
		end
		if
			not oldest
			or (oldest.priority and not slot.priority)
			or (oldest.priority == slot.priority and slot.start < oldest.start)
		then
			oldest = slot
		end
	end
	local limit = math.min(profile.Limit, self.capacity)
	if not priority then
		limit = math.max(1, math.floor(limit * (1 - Config.Detail.Reserve)))
	end
	local slot = oldest
	if (not slot or slot.active) and #list < limit and self.size >= self.capacity then
		makeRoom(self, priority, list)
	end
	if (not slot or slot.active) and #list < limit and self.size < self.capacity then
		slot = self.create(profile)
		slot.profile = profile
		table.insert(list, slot)
		self.size += 1
	end
	if not slot or (slot.active and slot.priority and not priority) then
		return nil
	end
	if slot.active then
		self.reset(slot)
	end
	slot.active = true
	slot.start = now
	slot.priority = priority
	return slot
end

-- Conservar durante una ráfaga, soltar también las instancias de los perfiles ociosos.
function Pool:step(now, dt, update)
	for _, list in self.lists do
		for i = #list, 1, -1 do
			local slot = list[i]
			if slot.active and not update(slot, now, dt) then
				self.reset(slot)
				slot.active = false
			end
			if not slot.active and now - slot.start >= Config.IdleSeconds then
				discard(self, list, i)
			end
		end
	end
end

function Pool.light(enabled, priority)
	if enabled then
		local cap = if priority then limits.Lights else math.max(1, limits.Lights - 1)
		if lights >= cap then
			return false
		end
		lights += 1
	else
		lights -= 1
	end
	return true
end

-- Configura una sola vez. El historial del último segundo sobrevive al reciclaje.
function Pool.emitter(parent, name, props)
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	e.Enabled = false
	e.Rate = 0
	e.LightInfluence = 0
	e.SpreadAngle = Vector2.new(180, 180)
	e.Rotation = NumberRange.new(0, 360)
	for property, value in props do
		e[property] = value
	end
	e.Parent = parent
	return { object = e, history = {}, rate = 0, live = 0 }
end

-- Cada emisión se descuenta cuando acaba su vida máxima, incluso en el humo móvil.
function Pool.expire(channel, now, clear)
	for i = #channel.history, 1, -1 do
		local event = channel.history[i]
		if event.live and (clear or now >= event.death) then
			particles -= event.count
			channel.live -= event.count
			event.live = false
		end
		if now >= event.second and not event.live then
			channel.rate -= event.count
			table.remove(channel.history, i)
		end
	end
	if clear then
		channel.object:Clear()
	end
end

function Pool.emit(channel, now, amount, priority)
	local cap = if priority
		then limits.Particles
		else math.floor(limits.Particles * (1 - Config.Detail.Reserve))
	local count = math.min(amount, cap - particles, limits.Rate - channel.rate)
	if count <= 0 then
		return
	end
	channel.object:Emit(count)
	table.insert(
		channel.history,
		{ count = count, death = now + channel.object.Lifetime.Max, second = now + 1, live = true }
	)
	channel.rate += count
	channel.live += count
	particles += count
end
return Pool
