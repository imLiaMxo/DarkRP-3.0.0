local MODULE = DarkRP.Modules:Get("scoreboard")

local UI = DarkRP.UI
local L = DarkRP.L
local Config = DarkRP.Config
local Permissions = DarkRP.Permissions
local BOARD_WIDTH = 760
local BOARD_HEIGHT = 0.7
local HEADER_HEIGHT = 58
local ROW_HEIGHT = 40
local TEAM_HEIGHT = 30
local AVATAR_SIZE = 28
local AVATAR_RESOLUTION = 32
local COUNT_ICON_SCALE = 1.1
local DEFAULT_GROUP = "user"
local REFRESH_INTERVAL = 1
local ROW_GAP = 2

local board

local function byTeamThenName(left, right)
	if left:Team() ~= right:Team() then return left:Team() < right:Team() end

	return left:Nick() < right:Nick()
end

local function groupLabel(ply)
	if not Config:Get("scoreboard.showGroups") then return nil end

	local groupId = Permissions:GetPrimaryGroup(ply)
	local group = Permissions:GetGroup(groupId)

	if not group or groupId == DEFAULT_GROUP then return nil end

	return group.name, group.color
end

local function openPlayerMenu(ply)
	local menu = UI:ContextMenu()

	menu:AddOption(L("scoreboard.copy_steamid"), function()
		SetClipboardText(ply:SteamID())
	end, "copy")

	menu:AddOption(L("scoreboard.open_profile"), function()
		ply:ShowProfile()
	end, "user")

	menu:Open()
end

local function addTeamHeader(parent, teamIndex)
	local header = UI:Row(parent, UI:Scale(TEAM_HEIGHT), false)
	local color = team.GetColor(teamIndex)
	local name = team.GetName(teamIndex)

	header.Paint = function(_, _, height)
		UI:Rect(0, 0, UI:Metric("accentWidth"), height, color)
		UI:Text(name, "BodyBold", UI:Metric("padding"), height / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function addPlayerRow(parent, ply)
	local row = vgui.Create("DButton", parent)
	local avatarSize = UI:Scale(AVATAR_SIZE)
	local inset = (UI:Scale(ROW_HEIGHT) - avatarSize) / 2
	local avatar = vgui.Create("AvatarImage", row)

	row:SetText("")
	row:Dock(TOP)
	row:SetTall(UI:Scale(ROW_HEIGHT))
	row:DockMargin(0, 0, 0, UI:Scale(ROW_GAP))
	row.DoRightClick = function() openPlayerMenu(ply) end
	row.DoClick = row.DoRightClick
	avatar:SetPos(inset, inset)
	avatar:SetSize(avatarSize, avatarSize)
	avatar:SetPlayer(ply, AVATAR_RESOLUTION)
	avatar:SetMouseInputEnabled(false)

	row.Paint = function(control, width, height)
		if not IsValid(ply) then return true end

		local colors = UI.colors
		local padding = UI:Metric("padding")
		local label, color = groupLabel(ply)

		UI:Box(0, 0, width, height, control:IsHovered() and colors.hover or colors.surface)
		UI:Text(ply:Nick(), "Body", inset * 2 + avatarSize, height / 2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if label then
			UI:Badge(label, "Small", width / 2, height / 2, colors.raised, color)
		end

		UI:Text(L("scoreboard.ping", ply:Ping()), "Small", width - padding, height / 2, colors.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		return true
	end
end

local function populate(list)
	list:Clear()

	local players = {}

	for _, ply in player.Iterator() do
		players[#players + 1] = ply
	end

	table.sort(players, byTeamThenName)

	local currentTeam

	for _, ply in ipairs(players) do
		if ply:Team() ~= currentTeam then
			currentTeam = ply:Team()
			addTeamHeader(list, currentTeam)
		end

		addPlayerRow(list, ply)
	end
end

local function paintBoard(panel, width, height)
	local colors = UI.colors
	local radius = UI:Metric("radius")
	local padding = UI:Metric("padding")
	local header = UI:Scale(HEADER_HEIGHT)
	local iconSize = UI:Metric("iconSize") * COUNT_ICON_SCALE
	local count = panel.countLabel
	local countWidth = UI:TextSize(count, "Body")

	UI:Surface(0, 0, width, height, colors.background, nil, true)
	UI:BoxEx(0, 0, width, header, colors.surface, radius, radius, 0, 0)
	UI:Heading(Config:Get("interface.serverName"), padding, 0, header, "Title")
	UI:Text(count, "Body", width - padding, header / 2, colors.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	UI:Icon("users", width - padding * 2 - countWidth, header / 2, iconSize, colors.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function create()
	local _, screenHeight = UI:ScreenSize()
	local padding = UI:Metric("padding")
	local panel = vgui.Create("DarkRP.Panel")

	panel:SetSize(UI:Scale(BOARD_WIDTH), screenHeight * BOARD_HEIGHT)
	panel:Center()
	panel:DockPadding(padding, UI:Scale(HEADER_HEIGHT) + padding, padding, padding)
	panel.Paint = paintBoard
	panel.list = UI:Scroll(panel)
	panel.list:Dock(FILL)
	panel.nextRefresh = 0
	panel.countLabel = ""

	panel.Think = function(control)
		if control.nextRefresh > RealTime() then return end

		control.nextRefresh = RealTime() + REFRESH_INTERVAL
		control.countLabel = L("scoreboard.players", player.GetCount(), game.MaxPlayers())
		populate(control.list)
	end

	return panel
end

MODULE:Hook("ScoreboardShow", "show-scoreboard", function()
	if not IsValid(board) then
		board = create()
	end

	board:SetVisible(true)
	board:MakePopup()
	board:SetKeyboardInputEnabled(false)

	return true
end)

MODULE:Hook("ScoreboardHide", "hide-scoreboard", function()
	if IsValid(board) then
		board:SetVisible(false)
	end

	return true
end)

MODULE:On("InterfaceRescaled", "rebuild-scoreboard", function()
	if not IsValid(board) then return end

	board:Remove()
	board = nil
end)
