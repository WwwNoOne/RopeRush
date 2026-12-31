-- Solo se construyen las geometrías solicitadas. Como máximo hay una copia
-- editable temporal. El molde final es inmutable y se comparte durante la sesión.
local Catalog = require(script.Parent.Catalog)
local cache = {}
local queue = {}
local building = false
local Cache = {}

local function process()
	while #queue > 0 do
		local job = table.remove(queue, 1)
		local key = job.key
		local ok, result = pcall(job.build, key)
		if ok and result then
			cache[key] = result
		else
			warn("Modelo básico para ", key, ": ", result or "presupuesto de mallas agotado")
			task.delay(30, function()
				cache[key] = nil
			end)
		end
	end
	building = false
end

-- El marcador false evita encolar varias veces el mismo molde mientras se carga.
function Cache.ready(key, build)
	if cache[key] == nil then
		cache[key] = false
		table.insert(queue, { key = key, build = build or Catalog.build })
		if not building then
			building = true
			task.defer(process)
		end
	end
	return cache[key] ~= false
end

function Cache.take(key, scale)
	local shape = cache[key]
	local part = shape.part:Clone()
	part.Size *= scale
	return { part = part, key = key, offset = CFrame.new(shape.offset.Position * scale) }
end

function Cache.release(item)
	item.part:Destroy()
end
return Cache
