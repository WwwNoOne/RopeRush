local clips = require(script.Parent.Parent.FlightPoses)
local Config = require(script.Parent.Parent.Config.Combat)
local Mantle = require(script.Parent.Parent.Config.Movement).Mantle
local launcherPose = require(script.Parent.LauncherPose)
local weaponPoses = require(script.Parent.Parent.Config.WeaponPoses)

local function sample(name, elapsed)
	local frames = clips[name]
	local duration = frames[#frames][1]
	if name == "Swing" or name == "Glide" or name == "WallClimb" then
		elapsed %= duration
	elseif name == "Mantle" then
		elapsed /= Mantle.Duration
	end
	for i = 2, #frames do
		local a, b = frames[i - 1], frames[i]
		if elapsed <= b[1] then
			local t = math.clamp((elapsed - a[1]) / (b[1] - a[1]), 0, 1)
			return a[2], b[2], t * t * (3 - 2 * t)
		end
	end
	return frames[#frames][2], frames[#frames][2], 0
end

local parts = {
	Root = "LowerTorso",
	Waist = "UpperTorso",
	Neck = "Head",
	RightShoulder = "RightUpperArm",
	RightElbow = "RightLowerArm",
	RightWrist = "RightHand",
	LeftShoulder = "LeftUpperArm",
	LeftElbow = "LeftLowerArm",
	LeftWrist = "LeftHand",
	RightHip = "RightUpperLeg",
	RightKnee = "RightLowerLeg",
	RightAnkle = "RightFoot",
	LeftHip = "LeftUpperLeg",
	LeftKnee = "LeftLowerLeg",
	LeftAnkle = "LeftFoot",
}

local function phase(humanoid, root, previous, elapsed)
	if humanoid:GetAttribute("WallContact") then
		if humanoid:GetAttribute("WallTop") then
			return "Mantle"
		end
		return humanoid:GetAttribute("WallClimbing") and "WallClimb" or "WallGrip"
	end
	if root:GetAttribute("RushAnchor") then
		if previous == "Swing" or (previous == "Cast" and elapsed >= 0.23) then
			return "Swing"
		end
		return "Cast"
	end
	if
		time() - (humanoid:GetAttribute("WallKickAt") or -1) < 0.42
		and root:GetAttribute("RushFlying")
	then
		return "WallKick"
	end
	if root:GetAttribute("RushFlying") then
		if
			previous == "Swing"
			or previous == "Cast"
			or (previous == "Release" and elapsed < 0.42)
		then
			return "Release"
		end
		return root.AssemblyLinearVelocity.Y < -42 and "Dive" or "Glide"
	end
	if
		previous == "WallGrip"
		or previous == "WallClimb"
		or previous == "Mantle"
		or previous == "WallKick"
	then
		return nil
	end
	if previous and (previous ~= "Land" or elapsed < 0.42) then
		return "Land"
	end
	return nil
end

local function reach(torso, anchor)
	local direction = torso.CFrame:VectorToObjectSpace((anchor - torso.Position).Unit)
	local forward = math.abs(direction.Z) > 0.96 and Vector3.xAxis or Vector3.zAxis
	local right = forward:Cross(direction).Unit
	return CFrame.fromMatrix(Vector3.zero, right, -direction)
end

local function simulate(_, humanoid, root, _, dt)
	if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		return
	end
	local character = root.Parent
	local old = humanoid:GetAttribute("RushClip")
	local elapsed = humanoid:GetAttribute("RushTime") or 0
	local clip = phase(humanoid, root, old, elapsed)
	if humanoid.Health <= 0 or humanoid.Sit then
		clip = nil
	end
	if old ~= clip then
		humanoid:SetAttribute("RushPrior", old)
		humanoid:SetAttribute("RushPriorTime", elapsed)
		humanoid:SetAttribute("RushClip", clip)
		elapsed = 0
	end
	if not clip then
		return
	end
	elapsed += dt
	humanoid:SetAttribute("RushTime", elapsed)
	local a, b, t = sample(clip, elapsed)
	local prior = humanoid:GetAttribute("RushPrior")
	local mix = math.min(elapsed / 0.105, 1)
	local from, to, blend
	if prior and mix < 1 then
		from, to, blend = sample(prior, humanoid:GetAttribute("RushPriorTime"))
	end
	local anchor = root:GetAttribute("RushAnchor")
	local torso = character:FindFirstChild("UpperTorso")
	local lean = math.clamp(
		-root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity).X / 170,
		-0.52,
		0.52
	)
	for name, partName in parts do
		local part = character:FindFirstChild(partName)
		local joint = part and part:FindFirstChild(name)
		if not joint then
			continue
		end
		local target = a[name]:Lerp(b[name], t)
		if name == "RightShoulder" and anchor and torso and (clip == "Swing" or elapsed > 0.07) then
			target = reach(torso, anchor)
		elseif name == "Root" and clip ~= "Land" then
			target = CFrame.Angles(0, 0, lean) * target
		end
		if mix < 1 then
			local start = from and from[name]:Lerp(to[name], blend) or joint.Transform
			target = start:Lerp(target, mix)
		end
		if clip == "Land" then
			target = target:Lerp(joint.Transform, math.clamp((elapsed - 0.23) / 0.19, 0, 1))
		elseif clip == "Mantle" then
			target = target:Lerp(
				joint.Transform,
				math.clamp((elapsed / Mantle.Duration - 0.68) / 0.32, 0, 1)
			)
		end
		joint.Transform = target
	end
end

-- Apunta el brazo libre tras animar el cuerpo. La cuerda conserva la mano al balancearse.
local function pointWeapon(root, humanoid, context)
	if root:GetAttribute("RushAnchor") or not root.Parent:GetAttribute("WeaponId") then
		return
	end
	local id = root.Parent:GetAttribute("WeaponId")
	if weaponPoses[id] then
		launcherPose(root.Parent, humanoid, context, id)
		return
	end
	local recent = time() - (root.Parent:GetAttribute("WeaponShotAt") or -1)
		< Config.Feedback.ArmHold
	if
		not recent
		and not root.Parent:GetAttribute("AirAimUntil")
		and not root.Parent:GetAttribute("WeaponPrepared")
	then
		return
	end
	local action = context:FindFirstChild("WeaponDirection")
	local direction = action and action:GetState()
	if not direction or not (math.abs(direction.Magnitude - 1) < 0.01) then
		return
	end
	local character = root.Parent
	local torso = character:FindFirstChild("UpperTorso")
	if not torso then
		return
	end
	local targets = {
		RightShoulder = reach(torso, torso.Position + direction),
		RightElbow = CFrame.identity,
		RightWrist = CFrame.identity,
	}
	for name, transform in targets do
		local part = character:FindFirstChild(parts[name])
		local joint = part and part:FindFirstChild(name)
		if joint then
			joint.Transform = transform
		end
	end
end

local function animate(player, humanoid, root, context, dt)
	simulate(player, humanoid, root, context, dt)
	if humanoid.Health > 0 and humanoid.RigType == Enum.HumanoidRigType.R15 then
		pointWeapon(root, humanoid, context)
	end
end
return { SimulatePlayer = animate }
