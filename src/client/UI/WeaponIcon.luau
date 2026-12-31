-- Arma en 3D dentro de la interfaz, con los mismos moldes que se ven en la mano.
local Catalog = require(script.Parent.Parent.Weapons.Catalog)
local Cache = require(script.Parent.Parent.Weapons.MeshCache)
local Theme = require(script.Parent.Theme)
local VIEW = 26 -- Campo visual en grados.
local TILT = CFrame.Angles(0, 0, math.rad(20))
local SIDE = CFrame.Angles(0, math.rad(-24), 0) * CFrame.Angles(math.rad(-14), 0, 0)

local Icon = {}
Icon.__index = Icon

function Icon.new(parent, properties)
	local self = setmetatable({}, Icon)
	self.view = Theme.make("ViewportFrame", parent, {
		Name = "Icon",
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(170, 170, 178),
		LightColor = Color3.fromRGB(205, 200, 190),
		LightDirection = Vector3.new(-0.4, -1, -0.7),
	})
	for name, value in properties do
		self.view[name] = value
	end
	self.camera = Theme.make("Camera", self.view, { FieldOfView = VIEW })
	self.view.CurrentCamera = self.camera
	self.distance = 1
	return self
end

local function build(self, spec)
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	local parts = {}
	for _, key in spec.parts do
		local item = Cache.take(key, 1)
		local half = item.part.Size / 2
		low = low:Min(item.offset.Position - half)
		high = high:Max(item.offset.Position + half)
		table.insert(parts, item)
	end
	local center = CFrame.new((low + high) / 2)
	for _, item in parts do
		item.part.CFrame = TILT * center:ToObjectSpace(item.offset)
		item.part.Parent = self.view
	end
	self.distance = (high - low).Magnitude * 0.47 / math.sin(math.rad(VIEW / 2))
	self:turn(0)
end

-- Gira la cámara alrededor del arma.
function Icon:turn(angle)
	self.camera.CFrame = CFrame.Angles(0, angle, 0) * SIDE * CFrame.new(0, 0, self.distance)
end

-- Los moldes se construyen de uno en uno: el arma aparece cuando están todos.
function Icon:show(id)
	if id == self.id then
		return
	end
	self.id = id
	for _, item in self.view:GetChildren() do
		if item:IsA("BasePart") then
			item:Destroy()
		end
	end
	local spec = Catalog.held[id]
	if not spec then
		return
	end
	task.spawn(function()
		while self.id == id do
			local ready = true
			for _, key in spec.parts do
				ready = Cache.ready(key) and ready
			end
			if ready then
				build(self, spec)
				return
			end
			task.wait(0.1)
		end
	end)
end

return Icon
