--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local CONTEXT_NAME = "GameplayContext"

-- Every group module, in the order they run each step. To add a group, add one require line.
local GROUPS: { any } = {
	require(script.Combat),
	require(script.PlayerMovement),
	require(script.Projectiles), -- Tras el movimiento: el empuje de una explosión tiene la última palabra.
	require(script.FlightAnimation),
}

local module = {}

----------------------------------------------------------------------
-- Input: one shared InputContext per player, holding every group's actions.
-- Runs on the server, OUTSIDE the simulation.
----------------------------------------------------------------------
local function ensureInputContext(player: Player)
	local context = player:FindFirstChild(CONTEXT_NAME)
	local isNew = context == nil
	if context == nil then
		context = Instance.new("InputContext")
		context.Name = CONTEXT_NAME
	end
	assert(context ~= nil, "Missing GameplayContext")
	for _, group in GROUPS do
		for _, spec in group.Actions or {} do
			if context:FindFirstChild(spec.Name) == nil then
				local action = Instance.new("InputAction")
				action.Name = spec.Name
				action.Type = spec.Type
				for _, key in spec.Keys do
					local binding = Instance.new("InputBinding")
					binding.KeyCode = key
					binding.Parent = action
				end
				if spec.Scriptable then
					local binding = Instance.new("InputBinding")
					binding.Name = "Computed"
					binding.Type = Enum.InputBindingType.Scriptable
					binding.Parent = action
				end
				action.Parent = context
			end
		end
	end
	if isNew then
		context.Parent = player
	end
end

local function checkActionNames()
	local seen = {}
	for _, group in GROUPS do
		for _, spec in group.Actions or {} do
			assert(
				not seen[spec.Name],
				"Two groups declare the action " .. spec.Name .. ": names must be unique"
			)
			assert(spec.Name ~= "JumpAction", "JumpAction is a built-in action name: pick another")
			seen[spec.Name] = true
		end
	end
end

----------------------------------------------------------------------
-- Simulation: runs on client and server, and again on every resimulation.
----------------------------------------------------------------------
function module.Simulate(deltaTime: number)
	for _, player in Players:GetPlayers() do -- every player, not only LocalPlayer
		local character = player.Character
		if character == nil then
			continue
		end
		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local context = player:FindFirstChild(CONTEXT_NAME)
		if root == nil or humanoid == nil or context == nil then
			continue
		end -- not ready yet: skip, never wait
		-- Rule 2: on the client, skip characters that are not predicted (usually other players).
		if RunService:GetPredictionStatus(root) == Enum.PredictionStatus.None then
			continue
		end
		for _, group in GROUPS do
			if group.SimulatePlayer then
				group.SimulatePlayer(player, humanoid, root, context, deltaTime)
			end
		end
	end
	for _, group in GROUPS do
		if group.Simulate then
			group.Simulate(deltaTime)
		end
	end
end

----------------------------------------------------------------------
-- El motor corta el paso con un error si una instancia supera 1024 bytes de atributos.
-- Avisa antes en Studio. Coste medido: nombre + 6 + valor.
----------------------------------------------------------------------
local ATTRIBUTE_WARNING = 850
local VALUE_BYTES = { boolean = 1, number = 8, Vector3 = 12, CFrame = 48 }

local function attributeBytes(instance: Instance): number
	local total = 0
	for name, value in instance:GetAttributes() do
		local size = type(value) == "string" and 4 + #value or VALUE_BYTES[typeof(value)] or 16
		total += #name + 6 + size
	end
	return total
end

local function watchAttributes()
	local warned = {}
	while task.wait(0.5) do
		for _, player in Players:GetPlayers() do
			local character = player.Character
			if not character then
				continue
			end
			for _, name in { "", "HumanoidRootPart", "Humanoid" } do
				local item = name == "" and character or character:FindFirstChild(name)
				local bytes = item and attributeBytes(item) or 0
				if bytes > ATTRIBUTE_WARNING and not warned[item.ClassName] then
					warned[item.ClassName] = true
					warn(`{item:GetFullName()} usa {bytes} de 1024 bytes de atributos`)
				end
			end
		end
	end
end

----------------------------------------------------------------------
-- Start: runs once on each side. NOT part of the simulation, so it has no restrictions.
----------------------------------------------------------------------
function module.Start()
	checkActionNames()
	for _, group in GROUPS do
		if group.Start then
			group.Start()
		end
	end
	if RunService:IsStudio() and RunService:IsServer() then
		task.spawn(watchAttributes)
	end
	if RunService:IsServer() then
		Players.PlayerAdded:Connect(ensureInputContext)
		for _, player in Players:GetPlayers() do -- players who joined before Start() ran
			ensureInputContext(player)
		end
	end
	RunService:BindToSimulation(module.Simulate, Enum.StepFrequency.Hz60)
end

return module
