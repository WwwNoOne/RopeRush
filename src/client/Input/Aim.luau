local CollectionService = game:GetService("CollectionService")
local Targeting = require(game.ReplicatedStorage.Shared.Grapple.Targeting)

-- Rayos alrededor de la mira, de dentro hacia fuera y primero hacia arriba.
local cone = {}
for _, degrees in { 2, 4.5 } do
	for _, turn in { 0, 45, -45, 90, -90, 135, -135, 180 } do
		table.insert(
			cone,
			CFrame.Angles(0, 0, math.rad(turn)) * CFrame.Angles(math.rad(degrees), 0, 0)
		)
	end
end

-- Un impacto directo tiene prioridad. Después busca un borde próximo a la mira
-- y por último los puntos de asistencia del circuito.
return function(camera, screenPosition, root, params)
	local ray = camera:ViewportPointToRay(screenPosition.X, screenPosition.Y)
	local origin = root.Position
	local function surface(direction)
		local hit = workspace:Raycast(ray.Origin, direction * (Targeting.Range + 30), params)
		return Targeting.valid(hit, origin) and Targeting.resolve(origin, hit.Position, params)
			or nil
	end
	local exact = surface(ray.Direction)
	if exact then
		return exact
	end
	local view = CFrame.lookAlong(ray.Origin, ray.Direction).Rotation
	for _, offset in cone do
		local near = surface((view * offset).LookVector)
		if near then
			return near
		end
	end
	local best, score = nil, -math.huge
	local flat = Vector3.new(ray.Direction.X, 0, ray.Direction.Z)
	if flat.Magnitude < 0.1 then
		return nil
	end
	flat = flat.Unit
	for _, part in CollectionService:GetTagged("SwingTarget") do
		if not part:IsA("BasePart") or not part:IsDescendantOf(workspace) then
			continue
		end
		local delta = part.Position - origin
		local horizontal = Vector3.new(delta.X, 0, delta.Z)
		if horizontal.Magnitude < 12 or delta.Magnitude > Targeting.Range or delta.Y < -10 then
			continue
		end
		local alignment = flat:Dot(horizontal.Unit)
		local rank = alignment * 2 + ray.Direction:Dot(delta.Unit) * 0.26 - delta.Magnitude / 290
		if alignment < 0.68 or rank <= score then
			continue
		end
		local result = workspace:Raycast(origin, delta, params)
		if Targeting.valid(result, origin) and (result.Position - part.Position).Magnitude < 10 then
			best, score = result.Position, rank
		end
	end
	return best
end
