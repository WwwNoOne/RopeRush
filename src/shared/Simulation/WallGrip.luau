local Targeting = require(script.Parent.Parent.Grapple.Targeting)
local grip = require(script.Parent.Parent.FlightPoses).WallGrip[2][2]
local WallGrip = {}

local COOLDOWN = 5
local UP = Vector3.yAxis
local arm = {
	{ "LowerTorso", "Root" },
	{ "UpperTorso", "Waist" },
	{ "LeftUpperArm", "LeftShoulder" },
	{ "LeftLowerArm", "LeftElbow" },
	{ "LeftHand", "LeftWrist" },
}

-- Calcula el alcance una vez al agarrarse, con las proporciones reales del avatar.
local function palmOffset(character)
	local pose = CFrame.identity
	for _, pair in arm do
		local part = character:FindFirstChild(pair[1])
		local joint = part and part:FindFirstChild(pair[2])
		if not joint then
			return Vector3.new(-0.85, 1.4, -1.75)
		end
		pose = pose * joint.C0 * grip[pair[2]] * joint.C1:Inverse()
	end
	local size = character.LeftHand.Size
	local depth = math.abs(pose.XVector.Z) * size.X
		+ math.abs(pose.YVector.Z) * size.Y
		+ math.abs(pose.ZVector.Z) * size.Z
	return Vector3.new(pose.X, pose.Y, math.clamp(pose.Z - depth / 2, -2.7, -1.1))
end

local function wallAt(origin, direction, params)
	local hit = workspace:Raycast(origin, direction, params)
	if hit and hit.Instance.Anchored and math.abs(hit.Normal.Y) < 0.12 then
		return hit
	end
	return nil
end

local function jumpDown(player)
	local contexts = player:FindFirstChild("InputContexts")
	local controls = contexts and contexts:FindFirstChild("CharacterContext")
	local jump = controls and controls:FindFirstChild("JumpAction")
	return jump ~= nil and jump:GetState()
end

function WallGrip.release(root)
	if not root:GetAttribute("WallContact") then
		return
	end
	root:SetAttribute("WallContact", nil)
	root:SetAttribute("WallPalm", nil)
	root:SetAttribute("WallReadyAt", time() + COOLDOWN)
end

local function hold(root, contact)
	root.CFrame = contact
	root.AssemblyAngularVelocity = Vector3.zero
	root.AssemblyLinearVelocity = Vector3.zero
end

local function supported(contact, palm, params)
	local gap = -palm.Z
	local direction = contact.LookVector * (gap + 0.3)
	local hit = wallAt(contact.Position, direction, params)
	if
		not hit
		or math.abs(hit.Distance - gap) > 0.2
		or hit.Normal:Dot(contact.LookVector) > -0.98
	then
		return false
	end
	local hand = contact.Position + UP * palm.Y + contact.RightVector * palm.X
	local support = wallAt(hand, direction, params)
	return support and math.abs(support.Distance - gap) < 0.25
end

function WallGrip.step(player, root, grounded, anchor)
	local down = jumpDown(player)
	local pressed = down and not root:GetAttribute("RushJumpDown")
	if down ~= (root:GetAttribute("RushJumpDown") == true) then
		root:SetAttribute("RushJumpDown", down)
		if not down then
			root:SetAttribute("WallJumpHeld", nil)
		end
	end
	local contact = root:GetAttribute("WallContact")
	if anchor or grounded then
		WallGrip.release(root)
		return false
	end
	if contact then
		local stable = (root.Position - contact.Position).Magnitude < 1
			and supported(contact, root:GetAttribute("WallPalm"), Targeting.params(root.Parent))
		if not stable or pressed then
			WallGrip.release(root)
			local jump = stable and pressed
			if jump then
				root:SetAttribute("WallKickAt", time())
				root:SetAttribute("WallJumpHeld", true)
			end
			root.AssemblyLinearVelocity = UP * (jump and 80 or -10)
				- contact.LookVector * (jump and 13 or 6)
			return true
		end
		hold(root, contact)
		return true
	end
	if time() < (root:GetAttribute("WallReadyAt") or 0) or root.AssemblyLinearVelocity.Y > 8 then
		return false
	end
	local forward = root.CFrame.LookVector
	local params = Targeting.params(root.Parent)
	local hit = wallAt(root.Position, forward * 2.9, params)
	if not hit or hit.Normal:Dot(forward) > -0.65 then
		return false
	end
	local normal = Vector3.new(hit.Normal.X, 0, hit.Normal.Z).Unit
	local palm = palmOffset(root.Parent)
	local position = hit.Position - normal * palm.Z
	contact = CFrame.lookAt(position, position - normal)
	if not supported(contact, palm, params) then
		return false
	end
	root:SetAttribute("WallContact", contact)
	root:SetAttribute("WallPalm", palm)
	root:SetAttribute("RushFlying", false)
	root:SetAttribute("RushMomentum", nil)
	root:SetAttribute("RushGrace", 0)
	hold(root, contact)
	return true
end

return WallGrip
