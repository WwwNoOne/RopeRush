-- Molde local compartido por todas las copias de un arma. +X apunta a la boca.
local AssetService = game:GetService("AssetService")
local Geometry = {}
Geometry.__index = Geometry

function Geometry.new()
	local mesh = AssetService:CreateEditableMesh()
	if not mesh then
		return nil
	end
	return setmetatable({ mesh = mesh, vertices = {}, colors = {}, normals = {} }, Geometry)
end

-- Comparte posiciones, colores y normales. No hay texturas ni piezas por detalle.
local function vertex(self, point)
	local id = self.vertices[point]
	if not id then
		id = self.mesh:AddVertex(point)
		self.vertices[point] = id
	end
	return id
end

function Geometry:triangle(a, b, c, tint, outward)
	local normal = (b - a):Cross(c - a)
	if normal.Magnitude < 0.000001 then
		return
	end
	if outward and normal:Dot(outward) < 0 then
		b, c = c, b
		normal = -normal
	end
	normal = normal.Unit
	local mesh = self.mesh
	local color = self.colors[tint] or mesh:AddColor(tint, 1)
	local n = self.normals[normal] or mesh:AddNormal(normal)
	self.colors[tint] = color
	self.normals[normal] = n
	local face = mesh:AddTriangle(vertex(self, a), vertex(self, b), vertex(self, c))
	mesh:SetFaceColors(face, { color, color, color })
	mesh:SetFaceNormals(face, { n, n, n })
end

function Geometry:quad(a, b, c, d, tint, outward)
	self:triangle(a, b, c, tint, outward)
	self:triangle(a, c, d, tint, outward)
end

-- Gira un perfil (posición, radio, color del tramo) en torno al cañón.
function Geometry:turn(profile, sides, frame)
	frame = frame or CFrame.identity
	local previous
	for _, row in profile do
		local ring = {}
		for i = 1, sides do
			local t = (i - 1) * 2 * math.pi / sides
			ring[i] = frame * Vector3.new(row[1], math.sin(t) * row[2], math.cos(t) * row[2])
		end
		if previous and row[3] then
			for i = 1, sides do
				local j = i % sides + 1
				self:quad(previous[i], ring[i], ring[j], previous[j], row[3])
			end
		end
		previous = ring
	end
end

-- Extruye un contorno convexo en el plano lateral. Se usa en empuñaduras y aletas.
function Geometry:prism(outline, width, color, frame)
	frame = frame or CFrame.identity
	local front, back, center = {}, {}, Vector3.zero
	for i, p in outline do
		local v = frame * Vector3.new(p[1], p[2], 0)
		center += v / #outline
		front[i] = v + frame.ZVector * width / 2
		back[i] = v - frame.ZVector * width / 2
	end
	for i = 1, #outline do
		local j = i % #outline + 1
		self:quad(front[i], front[j], back[j], back[i], color, (front[i] + back[j]) / 2 - center)
		if i > 1 and j ~= 1 then
			self:triangle(front[1], front[i], front[j], color, frame.ZVector)
			self:triangle(back[1], back[i], back[j], color, -frame.ZVector)
		end
	end
end

-- Centra los vértices y conserva el origen de diseño de cada pieza animada.
function Geometry:finish(name)
	local mesh = self.mesh
	local center = mesh:GetCenter()
	for point, id in self.vertices do
		mesh:SetPosition(id, point - center)
	end
	mesh:RemoveUnused()
	-- La geometría queda fija. Liberar la copia editable antes de iniciar la
	-- siguiente evita agotar el presupuesto al alternar armas con tiros en vuelo.
	local ok, status, content = pcall(function()
		return AssetService:CreateDataModelContentAsync(Content.fromObject(mesh))
	end)
	mesh:Destroy()
	if not ok then
		error(status)
	end
	if status ~= Enum.CreateContentResult.Success then
		return nil
	end
	local part = AssetService:CreateMeshPartAsync(content, {
		CollisionFidelity = Enum.CollisionFidelity.Box,
	})
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = Color3.new(1, 1, 1)
	return { part = part, offset = CFrame.new(center) }
end

return Geometry
