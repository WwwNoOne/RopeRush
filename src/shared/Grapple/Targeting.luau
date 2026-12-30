local Targeting = { Range = 195 }

function Targeting.params(character)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	params.RespectCanCollide = true
	params.IgnoreWater = true
	return params
end

function Targeting.valid(hit, origin)
	if not hit then
		return false
	end
	local part = hit.Instance
	local distance = (hit.Position - origin).Magnitude
	return part.Anchored
		and not part:GetAttribute("NoGrapple")
		and distance >= 9
		and distance <= Targeting.Range
		and hit.Position.Y >= origin.Y - 16
		and (hit.Normal.Y < 0.85 or hit.Position.Y > origin.Y + 3)
end

-- Repite la prueba desde el avatar. La cámara puede ver por encima de un borde.
function Targeting.resolve(origin, point, params)
	local offset = point - origin
	local distance = offset.Magnitude
	if not (distance >= 8 and distance <= Targeting.Range + 1) then
		return nil
	end
	local hit = workspace:Raycast(origin, offset.Unit * (distance + 0.65), params)
	if Targeting.valid(hit, origin) and (hit.Position - point).Magnitude < 1 then
		return hit.Position
	end
	return nil
end

return Targeting
