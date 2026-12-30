-- Recorrido temporal para el lugar de pruebas vacío.
return function()
	if not game:GetService("RunService"):IsStudio() then
		return
	end
	local spawn = workspace:FindFirstChild("SpawnLocation")
	if not spawn or not workspace:FindFirstChild("Baseplate") then
		return
	end
	for _, object in workspace:GetChildren() do
		if
			object:IsA("BasePart")
			and object ~= spawn
			and object.Name ~= "Baseplate"
			and not object:IsA("Terrain")
		then
			return
		end
		if object:IsA("Model") and not object:FindFirstChildOfClass("Humanoid") then
			return
		end
	end
	local course = Instance.new("Model")
	course.Name = "SwingCourse"
	local ink = Color3.fromRGB(36, 48, 76)
	local chalk = Color3.fromRGB(215, 230, 242)
	local mint = Color3.fromRGB(24, 240, 211)
	local orange = Color3.fromRGB(255, 114, 45)
	local function block(name, frame, size, color, glow)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = frame
		p.Color = color
		p.Material = glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
		p.TopSurface = glow and Enum.SurfaceType.Smooth or Enum.SurfaceType.Studs
		p.Parent = course
		return p
	end
	local base = spawn.CFrame * CFrame.new(0, -spawn.Size.Y / 2, 0)
	-- Los brazos alternan de lado para despejar la trayectoria central.
	for lane = 0, 3 do
		local axis = base * CFrame.Angles(0, math.pi / 2 * lane, 0)
		for index, height in { 52, 72, 62, 86 } do
			local side = index % 2 == 0 and -1 or 1
			local color = side == 1 and mint or orange
			local frame = axis * CFrame.new(0, 0, -58 - (index - 1) * 92)
			local function at(x, y, z)
				return frame * CFrame.new(x * side, y, z or 0)
			end
			block("Tower", at(39, height / 2), Vector3.new(14, height, 18), ink)
			block("Foot", at(39, 3), Vector3.new(20, 6, 24), chalk)
			block("Spine", at(31.8, height / 2), Vector3.new(0.5, height - 4, 4), color)
			block("Cap", at(39, height - 4), Vector3.new(16, 6, 20), chalk)
			block("Arm", at(24, height), Vector3.new(44, 4, 9), ink)
			block("Rail", at(24, height + 2.5), Vector3.new(44, 1, 9), color)
			block("Socket", at(6, height - 1), Vector3.new(10, 9, 11), color):AddTag("SwingTarget")
			block("Target", at(6, height - 1, 5.6), Vector3.new(6, 6, 0.3), ink)
			block("Core", at(6, height - 1, 5.85), Vector3.new(3, 3, 0.4), color, true)
			for i = 1, 3 do
				block("Lane", at(0, 0.04, 12 * i), Vector3.new(0.7, 0.08, 6), chalk)
			end
		end
	end
	course.Parent = workspace
end
