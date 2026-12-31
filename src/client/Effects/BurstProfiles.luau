-- Compila una receta inmutable al recibir el primer impacto de cada tipo.
-- Cada foco toma sus propiedades una sola vez al crearse.
local Effects = require(game.ReplicatedStorage.Shared.Config.Effects)
local base = Effects.Explosions.Missile
local Art = require(script.Parent.CelArt)
local cache = {}
local NAVY = Color3.fromRGB(20, 38, 77)
local SOOT = Color3.fromRGB(58, 40, 84)
local colors = ColorSequence.new

local function resize(size, scale)
	local keys = {}
	for i, k in size.Keypoints do
		keys[i] = NumberSequenceKeypoint.new(k.Time, k.Value * scale, k.Envelope * scale)
	end
	return NumberSequence.new(keys)
end

local function layerFor(template, style, scale)
	local name = template.Name
	local props = table.clone(template.Props)
	local layer = table.clone(template)
	layer.Props = props
	props.Size = resize(props.Size, scale)
	props.Speed = NumberRange.new(props.Speed.Min * scale, props.Speed.Max * scale)
	if name == "Onda" then
		props.Color = colors(style.Rim, style.Edge)
		props.Lifetime = NumberRange.new(style.Time)
	elseif name == "Nucleo" then
		props.Color = colors(style.Glint, style.Rim)
		if style.Mist then
			props.Texture = "rbxasset://textures/particles/smoke_main.dds"
			props.Color = colors(style.Rim, style.Edge)
		end
	elseif name == "Corona" then
		props.Color = colors(style.Rim, style.Edge)
		if style.Mist then
			props.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		end
		if style.Fire then
			props.Acceleration = Vector3.yAxis * 18
		end
	elseif name == "Chispas" then
		props.Color = colors(style.Glint, style.Accent)
		if style.Mist or style.Shape == "Peel" then
			props.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			props.Size = NumberSequence.new(1.7 * scale, 0.24)
		end
	elseif name == "Humo" then
		props.Color = colors(style.Edge, style.Mist and style.Rim or Color3.fromRGB(88, 93, 116))
		if style.Mist then
			props.Lifetime = NumberRange.new(0.4, 0.65)
		end
	elseif name == "Ascuas" then
		props.Color = colors(style.Rim, style.Accent)
	end
	return layer
end

-- Tintas y dibujos de una familia. Las aperturas sin daño no llevan anillo.
local function cel(style)
	local inks = style.Shape == "Glass" and Effects.Palettes.Fire
		or {
			Ink = NAVY,
			Coral = style.Edge,
			Orange = style.Body or style.Rim,
			Sun = if style.Body then style.Rim else style.Rim:Lerp(style.Glint, 0.45),
			Core = style.Glint,
			Ember = style.Smoke or style.Edge:Lerp(SOOT, 0.45),
			Piece = style.Accent,
			Shine = style.Accent:Lerp(Color3.new(1, 1, 1), 0.6),
		}
	return {
		Size = if style.Open then 0.9 else 0.74,
		Star = Art.key(style.Mist and "Splat" or "Star", inks, math.max(9, style.Points + 4)),
		Boom = Art.frames("Boom", inks, 4),
		Pieces = Art.key("Pieces", inks, style.Shape),
		Ring = not style.Open and Art.key("Arc", inks, 1) or nil,
	}
end

return function(id, blast)
	local spec = Effects.Weapons[id]
	if not spec or not spec.Explosion then
		return base
	end
	local name = spec.Explosion
	if Effects.Explosions[name] then
		local profile = Effects.Explosions[name]
		profile.Cel = profile.Cel or cel(profile.Wave)
		return profile
	end
	if cache[id] then
		return cache[id]
	end
	local style = table.clone(Effects.Variants[name])
	style.Open = blast.Damage == 0
	style.Glint = base.Wave.Glint
	local profile = table.clone(base)
	profile.Wave = style
	profile.Light = style.Rim
	profile.Flash = style.Glint:Lerp(style.Rim, 0.32)
	profile.FlashScale = style.Open and 0.27 or 0.45
	profile.FlashTime = math.min(0.1, style.Time * 0.24)
	profile.LightTime = style.Time * 0.4
	profile.Range = blast.Radius * 1.9
	profile.Brightness = if style.Open or style.Small then 0 else base.Brightness
	profile.Debris = style.Debris
	profile.Amount = style.Power
	profile.Cel = cel(style)
	profile.Layers = {}
	for _, layer in base.Layers do
		if style.Open and layer.Name == "Onda" then
			continue
		end
		if style.Small and (layer.Name == "Corona" or layer.Name == "Humo") then
			continue
		end
		table.insert(profile.Layers, layerFor(layer, style, blast.Radius / 11))
	end
	cache[id] = profile
	return profile
end
