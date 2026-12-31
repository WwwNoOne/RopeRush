-- Rellena las tablas de clasificación con los totales guardados.
local UserService = game:GetService("UserService")
local Config = require(game.ReplicatedStorage.Shared.Config.Lobby)
local Stats = require(script.Parent.Stats)
local rgb = Color3.fromRGB
local PLACES = { rgb(255, 192, 2), rgb(120, 220, 235), rgb(245, 248, 255), rgb(230, 130, 60) }
local REST = rgb(188, 196, 214)
local names = {} -- userId -> nombre visible

local Boards = {}

local function text(parent, position, size, align)
	local item = Instance.new("TextLabel")
	item.Position = position
	item.Size = size
	item.BackgroundTransparency = 1
	item.Font = Enum.Font.FredokaOne
	item.TextScaled = true
	item.TextXAlignment = align
	item.Text = ""
	item.Parent = parent
	return item
end

local function build(panel)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Ranking"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 24
	gui.LightInfluence = 0
	local empty =
		text(gui, UDim2.fromScale(0.1, 0.42), UDim2.fromScale(0.8, 0.1), Enum.TextXAlignment.Center)
	empty.TextColor3 = REST
	local rows = {}
	local height = 0.96 / Config.BoardRows
	for index = 1, Config.BoardRows do
		local row = Instance.new("Frame")
		row.Position = UDim2.fromScale(0.02, 0.02 + (index - 1) * height)
		row.Size = UDim2.fromScale(0.96, height)
		row.BackgroundTransparency = index % 2 == 0 and 1 or 0.93
		row.BackgroundColor3 = REST
		row.BorderSizePixel = 0
		row.Visible = false
		row.Parent = gui
		local left, right = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
		local place = text(row, UDim2.fromScale(0, 0.12), UDim2.fromScale(0.09, 0.76), right)
		place.Text = tostring(index)
		local photo = Instance.new("ImageLabel")
		photo.Position = UDim2.fromScale(0.115, 0.06)
		photo.Size = UDim2.fromScale(0.88, 0.88)
		photo.SizeConstraint = Enum.SizeConstraint.RelativeYY
		photo.BackgroundColor3 = REST
		photo.BackgroundTransparency = 0.7
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = photo
		photo.Parent = row
		local name = text(row, UDim2.fromScale(0.2, 0.12), UDim2.fromScale(0.54, 0.76), left)
		local value = text(row, UDim2.fromScale(0.76, 0.12), UDim2.fromScale(0.22, 0.76), right)
		for _, item in { place, name, value } do
			item.TextColor3 = PLACES[index] or REST
		end
		rows[index] = { frame = row, photo = photo, name = name, value = value }
	end
	gui.Parent = panel
	return { stat = panel:GetAttribute("Stat"), rows = rows, empty = empty }
end

local function learnNames(list)
	local missing = {}
	for _, entry in list do
		if not names[entry.Id] and entry.Id > 0 then
			table.insert(missing, entry.Id)
		end
	end
	if #missing == 0 then
		return
	end
	local ok, infos = pcall(UserService.GetUserInfosByUserIdsAsync, UserService, missing)
	for _, info in ok and infos or {} do
		names[info.Id] = info.DisplayName
	end
end

local function show(board, list)
	learnNames(list)
	board.empty.Text = #list == 0 and "Nadie ha puntuado todavía" or ""
	for index, row in board.rows do
		local entry = list[index]
		row.frame.Visible = entry ~= nil
		if entry then
			row.name.Text = names[entry.Id] or "Jugador"
			row.value.Text = tostring(entry.Value)
			row.photo.Image = `rbxthumb://type=AvatarHeadShot&id={entry.Id}&w=48&h=48`
		end
	end
end

function Boards.start(panels)
	local boards = {}
	for _, panel in panels do
		local board = build(panel)
		board.empty.Text = "Cargando…"
		table.insert(boards, board)
	end
	task.spawn(function()
		while true do
			Stats.flush()
			for _, board in boards do
				local list = Stats.top(board.stat)
				if list then
					show(board, list)
				elseif board.empty.Text ~= "" then
					board.empty.Text = "Clasificación no disponible"
				end
			end
			task.wait(Config.BoardRefresh)
		end
	end)
end

return Boards
