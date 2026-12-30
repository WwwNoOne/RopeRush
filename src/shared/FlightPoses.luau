-- R15, ángulos locales en grados. Las secuencias del dummy usan estas mismas poses.
local function rotate(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end

local function pose(
	root,
	waist,
	neck,
	right,
	left,
	rightElbow,
	leftElbow,
	rightLeg,
	leftLeg,
	rightKnee,
	leftKnee
)
	return {
		Root = root,
		Waist = waist,
		Neck = neck,
		RightShoulder = right,
		LeftShoulder = left,
		RightElbow = rotate(rightElbow),
		LeftElbow = rotate(leftElbow),
		RightWrist = rotate(-12),
		LeftWrist = rotate(9),
		RightHip = rightLeg,
		LeftHip = leftLeg,
		RightKnee = rotate(-rightKnee),
		LeftKnee = rotate(-leftKnee),
		RightAnkle = rotate(-14),
		LeftAnkle = rotate(-22),
	}
end

local windup = pose(
	rotate(-15, -12, -5),
	rotate(-9, -20),
	rotate(26, 26),
	rotate(-45, 0, 32),
	rotate(50, 0, -35),
	102,
	36,
	rotate(40, 0, 12),
	rotate(-13, 0, -8),
	58,
	39
)
local cast = pose(
	rotate(-9, 14, 6),
	rotate(4, 18, -5),
	rotate(12, -27),
	rotate(125, -12, 8),
	rotate(-62, 0, -48),
	6,
	15,
	rotate(-17, 0, 12),
	rotate(74, 0, -15),
	44,
	86
)
local hang = pose(
	rotate(19, 7, 9),
	rotate(-6, 8, -6),
	rotate(-10, -13),
	rotate(155, 0, 12),
	rotate(-28, 0, -57),
	12,
	27,
	rotate(46, 0, 14),
	rotate(-26, 0, -13),
	66,
	39
)
local pull = pose(
	rotate(35, 12, 5),
	rotate(-14, 5, -8),
	rotate(-17, -16),
	rotate(142, 0, 14),
	rotate(21, 0, -46),
	32,
	53,
	rotate(86, 0, 21),
	rotate(12, 0, -6),
	94,
	31
)
local tuck = pose(
	rotate(-23, 20, -19),
	rotate(-24, 12, 4),
	rotate(32, -26),
	rotate(32, 0, 64),
	rotate(-38, 0, -58),
	51,
	38,
	rotate(102, 0, 21),
	rotate(43, 0, -22),
	112,
	82
)
local soar = pose(
	rotate(-50, -8, -12),
	rotate(13, 6, 6),
	rotate(35, 5),
	rotate(-27, 0, 79),
	rotate(34, 0, -92),
	16,
	11,
	rotate(-16, 0, 14),
	rotate(28, 0, -23),
	25,
	67
)
local float = pose(
	rotate(-59, 3, 7),
	rotate(15, -6, -5),
	rotate(37, 5),
	rotate(12, 0, 100),
	rotate(-13, 0, -106),
	14,
	19,
	rotate(16, 0, 22),
	rotate(-11, 0, -14),
	44,
	21
)
local dive = pose(
	rotate(-72, 0, -4),
	rotate(8),
	rotate(41),
	rotate(-52, 0, 43),
	rotate(-48, 0, -41),
	12,
	16,
	rotate(5, 0, 9),
	rotate(-9, 0, -7),
	26,
	12
)
local brace = pose(
	rotate(-16),
	rotate(-14),
	rotate(18),
	rotate(-22, 0, 55),
	rotate(29, 0, -58),
	32,
	35,
	rotate(51, 0, 18),
	rotate(33, 0, -12),
	63,
	49
)
local land = pose(
	CFrame.new(0, -1.1, 0) * rotate(-26, 12, 6),
	rotate(-25, 8),
	rotate(37, -18),
	rotate(49, 0, 10),
	rotate(-49, 0, -51),
	9,
	23,
	rotate(56, 0, 18),
	rotate(103, 0, -21),
	104,
	103
)

-- La izquierda sostiene al personaje. La derecha queda libre hacia atrás.
local grip = pose(
	rotate(-6, -12, -6),
	rotate(3, -9, 4),
	rotate(12, 17),
	rotate(-35, 0, 38),
	rotate(119, 0, -12),
	36,
	23,
	rotate(71, 0, 38),
	rotate(109, 0, -37),
	82,
	104
)
grip.LeftWrist = rotate(-46, 0, -8)
local push = pose(
	rotate(8, -5, 2),
	rotate(7, 3, -2),
	rotate(18, 12),
	rotate(115, 0, 26),
	rotate(39, 0, -45),
	21,
	33,
	rotate(74, 0, 24),
	rotate(-17, 0, -13),
	98,
	28
)

-- Alterna rodillas y hombros. Al preparar un disparo la derecha queda libre.
local stepUp = pose(
	rotate(-12, 13, 5),
	rotate(5, 8, -4),
	rotate(15, -13),
	rotate(137, 0, 14),
	rotate(44, 0, -24),
	17,
	77,
	rotate(110, 0, 22),
	rotate(24, 0, -16),
	107,
	43
)
local over = pose(
	CFrame.new(0, -0.52, 0) * rotate(-38, -9, -6),
	rotate(-12),
	rotate(32),
	rotate(50, 0, 24),
	rotate(25, 0, -26),
	45,
	25,
	rotate(56, 0, 17),
	rotate(116, 0, -21),
	99,
	121
)

local clips = {
	WallClimb = { { 0, grip }, { 0.21, stepUp }, { 0.42, grip } },
	Mantle = { { 0, grip }, { 0.53, over }, { 1, brace } },
	WallGrip = { { 0, brace }, { 0.14, grip } },
	WallKick = { { 0, grip }, { 0.13, push }, { 0.42, soar } },
	Cast = { { 0, windup }, { 0.095, cast }, { 0.23, hang } },
	Swing = { { 0, hang }, { 0.48, pull }, { 1.12, hang } },
	Release = { { 0, pull }, { 0.15, tuck }, { 0.42, soar } },
	Glide = { { 0, soar }, { 0.79, float }, { 1.64, soar } },
	Dive = { { 0, soar }, { 0.26, dive } },
	Land = { { 0, brace }, { 0.105, land }, { 0.29, brace } },
}
return clips
