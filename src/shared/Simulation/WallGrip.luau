local Targeting = require(script.Parent.Parent.Grapple.Targeting)
local grip = require(script.Parent.Parent.FlightPoses).WallGrip[2][2]
-- El estado vive en el Humanoid: cada instancia admite 1024 bytes de atributos
-- y la raíz ya lleva los del movimiento y los del script Animate de Roblox.
local WallGrip = {}

local Config = require(script.Parent.Parent.Config.Movement)
local Wall = Config.Wall
local Ledge = Config.Mantle
local Surface = require(script.Parent.WallSurface)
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

-- Reutiliza el salto nativo del teclado, mando y pantalla táctil. Solo cuenta el flanco.
local function jumpDown(player)
	local contexts = player:FindFirstChild("InputContexts")
	local controls = contexts and contexts:FindFirstChild("CharacterContext")
	local jump = controls and controls:FindFirstChild("JumpAction")
	return jump ~= nil and jump:GetState()
end

local function jumpPressed(player, humanoid)
	local down = jumpDown(player)
	local pressed = down and not humanoid:GetAttribute("WallJumpDown")
	if down ~= (humanoid:GetAttribute("WallJumpDown") == true) then
		humanoid:SetAttribute("WallJumpDown", down)
		if not down then
			humanoid:SetAttribute("WallJumpHeld", nil)
		end
	end
	return pressed
end

-- WallContact permanece activo durante agarre, escalada y ascenso de borde.
function WallGrip.release(humanoid)
	if not humanoid:GetAttribute("WallContact") then
		return
	end
	for _, key in
		{
			"WallContact",
			"WallPalm",
			"WallRise",
			"WallClimbing",
			"WallCarry",
			"WallStart",
			"WallTop",
			"WallMantleAt",
		}
	do
		humanoid:SetAttribute(key, nil)
	end
end

local function hold(root, contact)
	root.CFrame = contact
	root.AssemblyAngularVelocity = Vector3.zero
	root.AssemblyLinearVelocity = Vector3.zero
end

-- Evita volver a la misma cara en el instante de soltarla.
local function leaveFace(humanoid, forward)
	humanoid:SetAttribute("WallLastFace", forward)
	humanoid:SetAttribute("WallReadyAt", time() + Wall.RegrabDelay)
	WallGrip.release(humanoid)
end

local function drop(humanoid, root, contact)
	local forward = contact.LookVector
	leaveFace(humanoid, forward)
	humanoid:SetAttribute("WallCoyote", time() + Wall.CoyoteTime)
	root.AssemblyLinearVelocity = -forward * Wall.DropOut - UP * Wall.DropDown
end

-- Impulsa hacia afuera y hacia donde apunte el jugador a lo largo de la pared.
local function kick(humanoid, root, forward, steer, feet, params)
	local frame = CFrame.lookAlong(root.Position, forward)
	local along = steer - forward * steer:Dot(forward)
	local velocity = UP * Surface.kickSpeed(frame, feet, params)
		- forward * Wall.KickOut
		+ along * Wall.KickSide
	local carry = humanoid:GetAttribute("WallCarry")
	if carry then
		local age = time() - humanoid:GetAttribute("WallStart")
		velocity += carry * math.clamp(1 - age / Wall.CarryDuration, 0, 1)
	end
	leaveFace(humanoid, forward)
	humanoid:SetAttribute("WallCoyote", nil)
	humanoid:SetAttribute("WallKickAt", time())
	humanoid:SetAttribute("WallJumpHeld", true)
	root:SetAttribute("RushFlying", true)
	root:SetAttribute("RushGrace", 0)
	root:SetAttribute("RushMomentum", Vector3.new(velocity.X, 0, velocity.Z))
	root.AssemblyLinearVelocity = velocity
end

-- Con una pared al alcance no hace falta agarrarse antes de saltar.
local function kickFace(humanoid, root, steer, params)
	local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
	local side = look:Cross(UP)
	local directions = { look, -look, side, -side }
	if steer.Magnitude >= Wall.MinInput then
		table.insert(directions, 1, steer.Unit)
	end
	for _, direction in directions do
		local forward = Surface.find(root.Position, direction, params)
		if forward then
			return forward
		end
	end
	if time() < (humanoid:GetAttribute("WallCoyote") or 0) then
		return humanoid:GetAttribute("WallLastFace")
	end
	return nil
end

-- La intención frontal inicia el contacto. Un roce rápido deja pasar al jugador.
-- Con el gancho en esa pared se aceptan también el rebote y la velocidad lateral.
local function approach(humanoid, root, toward, feet, params, hooked)
	local velocity = root.AssemblyLinearVelocity
	local forward, edge = Surface.find(root.Position, toward, params, hooked and Wall.HookReach)
	if not forward or (not hooked and velocity:Dot(forward) < -Wall.MaxRetreat) then
		return nil
	end
	local previous = humanoid:GetAttribute("WallLastFace")
	if
		previous
		and time() < (humanoid:GetAttribute("WallReadyAt") or 0)
		and previous:Dot(forward) > 0.97
	then
		return nil
	end
	local palm = palmOffset(root.Parent)
	local contact = CFrame.lookAlong(edge + forward * palm.Z, forward)
	local side = velocity:Dot(contact.RightVector)
	if
		(not hooked and math.abs(side) > Wall.MaxSideSpeed)
		or not Surface.clear(root.CFrame, feet, contact.Position - root.Position, params)
	then
		return nil
	end
	if
		not Surface.supported(contact, palm, params)
		and not Surface.landing(contact, palm, feet, params)
	then
		return nil
	end
	-- La velocidad de llegada continúa como subida en lugar de perderse.
	local rise = math.max(velocity.Y, velocity:Dot(forward) * Wall.ImpactRise)
	humanoid:SetAttribute("WallContact", contact)
	humanoid:SetAttribute("WallPalm", palm)
	humanoid:SetAttribute("WallStart", time())
	humanoid:SetAttribute("WallRise", math.clamp(rise, 0, Wall.MaxRise))
	humanoid:SetAttribute(
		"WallCarry",
		contact.RightVector * math.clamp(side * Wall.SideCarry, -Wall.MaxCarry, Wall.MaxCarry)
	)
	humanoid:SetAttribute("WallKickAt", nil)
	root:SetAttribute("RushFlying", false)
	root:SetAttribute("RushMomentum", nil)
	root:SetAttribute("RushGrace", 0)
	return contact
end

-- La raíz primero despeja el borde. La segunda fase entrega la velocidad de carrera.
local function mantle(humanoid, root, contact, top, feet, params, dt)
	local start = humanoid:GetAttribute("WallMantleAt")
	if not start then
		start = time()
		humanoid:SetAttribute("WallMantleAt", start)
		humanoid:SetAttribute("WallTop", top)
		humanoid:SetAttribute("WallClimbing", nil)
	end
	local t = math.min((time() - start + dt) / Ledge.Duration, 1)
	local lift = math.min(1, t / Ledge.LiftFraction)
	local cross = math.max(0, (t - Ledge.LiftFraction) / (1 - Ledge.LiftFraction))
	local rise = top.Y + feet + Ledge.Clearance - contact.Position.Y
	local goal = contact
		+ UP * (rise * lift * (2 - lift))
		+ contact.LookVector * ((top - contact.Position):Dot(contact.LookVector) * cross)
	local lip = top - contact.LookVector * (Ledge.Depth - Ledge.LipInset)
	if
		not Surface.stillThere(top, params)
		or not Surface.stillThere(lip, params)
		or not Surface.clear(root.CFrame, feet, goal.Position - root.Position, params)
	then
		drop(humanoid, root, contact)
		return
	end
	hold(root, goal)
	if t >= 1 then
		WallGrip.release(humanoid)
		root.AssemblyLinearVelocity = contact.LookVector * Config.RunSpeed
	end
end

-- Sube y se desplaza de lado por la cara. Cada eje se detiene por separado.
local function climb(humanoid, root, contact, steer, feet, params, dt)
	local palm = humanoid:GetAttribute("WallPalm")
	local rise = math.max(0, humanoid:GetAttribute("WallRise") - Wall.RiseDrag * dt)
	local climbing = steer:Dot(contact.LookVector) >= Wall.ClimbInput
	local side = steer:Dot(contact.RightVector)
	local moved = false
	local function try(step)
		if
			step.Magnitude > 0
			and Surface.clear(contact, feet, step, params)
			and Surface.supported(contact + step, palm, params)
		then
			contact += step
			moved = true
			return true
		end
		return false
	end
	if not try(UP * math.max(rise, climbing and Wall.ClimbSpeed or 0) * dt) then
		rise = 0
	end
	if math.abs(side) >= Wall.SideInput then
		try(contact.RightVector * side * Wall.SideSpeed * dt)
	end
	humanoid:SetAttribute("WallRise", rise)
	humanoid:SetAttribute("WallClimbing", moved or nil)
	humanoid:SetAttribute("WallContact", contact)
	hold(root, contact)
end

-- El gancho entrega al jugador a la pared de su ancla.
function WallGrip.catch(humanoid, root, toward)
	local params = Targeting.params(root.Parent)
	local feet = humanoid.HipHeight + root.Size.Y / 2
	local contact = approach(humanoid, root, toward, feet, params, true)
	if contact then
		hold(root, contact)
	end
	return contact ~= nil
end

-- Devuelve true cuando la pared ya resolvió la física completa de este paso.
function WallGrip.step(player, humanoid, root, grounded, anchor, steer, dt)
	local pressed = jumpPressed(player, humanoid)
	local contact = humanoid:GetAttribute("WallContact")
	local top = humanoid:GetAttribute("WallTop")
	if anchor then
		WallGrip.release(humanoid)
		return false
	end
	if grounded and not top then
		WallGrip.release(humanoid)
		if humanoid:GetAttribute("WallAirAt") then
			humanoid:SetAttribute("WallAirAt", nil)
			humanoid:SetAttribute("WallLastFace", nil)
			humanoid:SetAttribute("WallReadyAt", nil)
			humanoid:SetAttribute("WallCoyote", nil)
		end
		return false
	end
	local airAt = humanoid:GetAttribute("WallAirAt")
	if not airAt then
		airAt = time()
		humanoid:SetAttribute("WallAirAt", airAt)
	end
	local settled = time() - airAt >= Wall.AirDelay
	local params = Targeting.params(root.Parent)
	local feet = humanoid.HipHeight + root.Size.Y / 2
	if top then
		mantle(humanoid, root, contact, top, feet, params, dt)
		return true
	end
	if not contact then
		if pressed and settled then
			local forward = kickFace(humanoid, root, steer, params)
			if forward then
				kick(humanoid, root, forward, steer, feet, params)
				return true
			end
		end
		if
			not settled
			or steer.Magnitude < Wall.MinInput
			or time() < (humanoid:GetAttribute("WallAfterHook") or 0)
		then
			return false
		end
		contact = approach(humanoid, root, steer, feet, params)
		if not contact then
			return false
		end
	elseif (root.Position - contact.Position).Magnitude > 1 then
		drop(humanoid, root, contact)
		return true
	end
	local intent = steer:Dot(contact.LookVector)
	if pressed and intent < Wall.ClimbInput then
		kick(humanoid, root, contact.LookVector, steer, feet, params)
		return true
	elseif intent <= Wall.DropInput then
		drop(humanoid, root, contact)
		return true
	elseif pressed and time() >= (humanoid:GetAttribute("WallLeapAt") or 0) then
		humanoid:SetAttribute("WallRise", Wall.LeapSpeed)
		humanoid:SetAttribute("WallLeapAt", time() + Wall.LeapDelay)
	end
	local palm = humanoid:GetAttribute("WallPalm")
	if intent >= Wall.ClimbInput then
		top = Surface.landing(contact, palm, feet, params)
		if top then
			mantle(humanoid, root, contact, top, feet, params, dt)
			return true
		end
	end
	if not Surface.supported(contact, palm, params) then
		drop(humanoid, root, contact)
		return true
	end
	climb(humanoid, root, contact, steer, feet, params, dt)
	return true
end

return WallGrip
