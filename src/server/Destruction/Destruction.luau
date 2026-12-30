-- Corte recto del escenario. Solo el servidor cambia la geometría y las colisiones.
local GeometryService = game:GetService("GeometryService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Config = require(game.ReplicatedStorage.Shared.Config.Destruction)
local Destruction = {}

local OPTIONS = {
	-- La colisión precisa permite pasar, trepar y engancharse por el hueco.
	CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition,
	RenderFidelity = Enum.RenderFidelity.Automatic,
	SplitApart = true,
}
local cutters = {} -- nombre del cráter -> pieza cortadora
local records = {} -- pieza actual -> { origin, corner, color }
local origins = {} -- pieza original -> { parent, pieces }
local pending = {} -- pieza que se está cortando -> cortes en espera
local loose = {} -- pieza suelta del mapa -> posición inicial
local generation = 0

local function recordOf(part)
	local record = records[part]
	if not record then
		record = {
			origin = part,
			corner = part.CFrame * CFrame.new(-part.Size / 2),
			color = part.Color,
		}
		records[part] = record
		origins[part] = { parent = part.Parent, pieces = { [part] = true } }
	end
	return record
end

-- Alinea el cráter con la cuadrícula de la pieza original. Los impactos vecinos
-- comparten caras y la geometría no acumula astillas.
local function snap(record, position)
	local point = record.corner:PointToObjectSpace(position)
	local function odd(value)
		return math.floor(value / Config.Grid) * Config.Grid + Config.Grid / 2
	end
	return record.corner * CFrame.new(odd(point.X), odd(point.Y), odd(point.Z))
end

local function discard(part)
	local record = records[part]
	records[part] = nil
	pending[part] = nil
	if record then
		origins[record.origin].pieces[part] = nil
	end
	if record and record.origin == part then
		part.Parent = nil -- Se conserva para reconstruir el mapa al reiniciar.
	else
		part:Destroy()
	end
end

local function adopt(piece, source, record, parent)
	piece.Name = source.Name
	piece.Anchored = true
	for name, value in source:GetAttributes() do
		piece:SetAttribute(name, value)
	end
	for _, tag in source:GetTags() do
		piece:AddTag(tag)
	end
	records[piece] = record
	origins[record.origin].pieces[piece] = true
	piece.Parent = parent
end

local function volume(size)
	return size.X * size.Y * size.Z
end

-- Los impactos que llegan durante un corte se juntan en el siguiente.
local function process(part)
	local record = records[part]
	local jobs = pending[part]
	local started = generation
	local tools = {}
	for index, job in jobs do
		local heavy = part:IsA("PartOperation") and part.TriangleCount > Config.MaxTriangles
		local tool
		if heavy then
			tool = Instance.new("Part")
			tool.Size = Config.Craters[job.crater].Simple
		else
			tool = cutters[job.crater]:Clone()
		end
		tool.CFrame = snap(record, job.position)
		tool.Color = record.color:Lerp(Config.Scorch, Config.ScorchAmount)
		tool.Material = part.Material
		tools[index] = tool
	end
	table.clear(jobs)
	local ok, result = pcall(GeometryService.SubtractAsync, GeometryService, part, tools, OPTIONS)
	if started ~= generation or not records[part] then
		return -- El mapa se reinició mientras se calculaba.
	end
	if not ok then
		warn(`No se pudo cortar {part:GetFullName()}: {result}`)
		pending[part] = nil
		return
	end
	local parent = part.Parent
	local waiting = jobs
	pending[part] = nil
	for _, piece in result do
		if volume(piece.Size) >= Config.MinVolume then
			adopt(piece, part, record, parent)
			if #waiting > 0 then
				pending[piece] = table.clone(waiting)
				task.spawn(process, piece)
			end
		end
	end
	discard(part)
end

-- El impacto cae justo en la superficie. Entrar medio stud evita que un redondeo
-- elija la celda de fuera y deje un hueco demasiado poco profundo para subirse.
function Destruction.blast(surface, normal, crater)
	local position = surface - normal * 0.5
	local shape = Config.Craters[crater]
	if not shape or not cutters[crater] then
		return
	end
	for _, part in workspace:GetPartBoundsInRadius(position, shape.Reach) do
		if part:HasTag(Config.Tag) and part.Anchored then
			recordOf(part)
			local job = { position = position, crater = crater }
			if pending[part] then
				table.insert(pending[part], job)
			else
				pending[part] = { job }
				task.spawn(process, part)
			end
		end
	end
end

-- Devuelve cada pieza original a su sitio. Lo usará el inicio de cada ronda.
function Destruction.reset()
	generation += 1
	for origin, data in origins do
		for piece in data.pieces do
			if piece ~= origin then
				piece:Destroy()
			end
		end
		origin.Parent = data.parent
	end
	records, origins, pending = {}, {}, {}
	for part, frame in loose do
		if part.Parent then
			part.CFrame = frame
			part.AssemblyLinearVelocity = Vector3.zero
			part.AssemblyAngularVelocity = Vector3.zero
		end
	end
end

function Destruction.start()
	for _, part in workspace.Greybox:GetDescendants() do
		if part:IsA("BasePart") and not part.Anchored then
			loose[part] = part.CFrame
		end
	end
	for name, shape in Config.Craters do
		local boxes = {}
		for index, size in shape.Boxes do
			local box = Instance.new("Part")
			box.Size = size
			boxes[index] = box
		end
		local union = GeometryService:UnionAsync(
			boxes[1],
			{ table.unpack(boxes, 2) },
			{ SplitApart = false }
		)[1]
		union.UsePartColor = true
		cutters[name] = union
	end
	if RunService:IsStudio() then
		-- Permite reconstruir el mapa durante una prueba, mientras no hay rondas.
		local reset = Instance.new("BindableEvent")
		reset.Name = "ResetMap"
		reset.Event:Connect(Destruction.reset)
		reset.Parent = ServerStorage
	end
end

return Destruction
