local MODULE = DarkRP.Modules:Get("scoreboard")

local UI = DarkRP.UI
local L = DarkRP.L
local Config = DarkRP.Config
local Permissions = DarkRP.Permissions
local BOARD_WIDTH = 760
local BOARD_HEIGHT = 0.7
local ROW_HEIGHT = 38
local TEAM_HEIGHT = 30
local TEAM_BASELINE = 8
local AVATAR_SIZE = 24
local AVATAR_RESOLUTION = 32
local PING_DOT = 6
local PING_GOOD = 80
local PING_FAIR = 160
local HOVER_SPEED = 14
local ALPHA_MAX = 255
local DEFAULT_GROUP = "user"
local REFRESH_INTERVAL = 1
local ROW_GAP = 2
local COUNT_FORMAT = "%s  %d"

local rowFill = Color(0, 0, 0, 0)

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
	local caption = string.format(COUNT_FORMAT, string.upper(team.GetName(teamIndex)), team.NumPlayers(teamIndex))

	header:DockMargin(0, 0, 0, 0)
	header.Paint = function(_, _, height)
		UI:Caption(caption, UI:Metric("gap"), height - UI:Scale(TEAM_BASELINE), color, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end
end

local function pingColor(ping)
	local colors = UI.colors

	if ping < PING_GOOD then return colors.success end
	if ping < PING_FAIR then return colors.warning end

	return colors.danger
end

local function addPlayerRow(parent, ply)
	local row = vgui.Create("DButton", parent)
	local avatarSize = UI:Scale(AVATAR_SIZE)
	local inset = (UI:Scale(ROW_HEIGHT) - avatarSize) / 2
	local avatar = vgui.Create("AvatarImage", row)
	local hover = 0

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
		local padding = UI:Metric("gap")
		local middle = height / 2
		local label, color = groupLabel(ply)
		local ping = ply:Ping()
		local nameX = inset * 2 + avatarSize
		local dot = UI:Scale(PING_DOT)

		hover = UI:Approach(hover, control:IsHovered() and 1 or 0, HOVER_SPEED)
		UI:Box(0, 0, width, height, UI:Tint(rowFill, colors.hover, ALPHA_MAX * hover))

		local nameWidth = UI:Text(ply:Nick(), "Body", nameX, middle, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if label then
			UI:Badge(string.upper(label), nameX + nameWidth + padding, middle, color)
		end

		UI:Circle(width - padding - dot / 2, middle, dot, pingColor(ping))
		UI:Text(L("scoreboard.ping", ping), "Small", width - padding * 2 - dot, middle, colors.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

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

local function create()
	local _, screenHeight = UI:ScreenSize()
	local panel = vgui.Create("DarkRP.Frame")

	panel:SetSize(UI:Scale(BOARD_WIDTH), screenHeight * BOARD_HEIGHT)
	panel:Center()
	panel:SetHeading(Config:Get("interface.serverName"))
	panel:SetIcon("users")
	panel:SetDraggable(false)
	panel.closeButton:SetVisible(false)
	panel.list = UI:Scroll(panel)
	panel.list:Dock(FILL)
	panel.nextRefresh = 0

	panel.Think = function(control)
		if control.nextRefresh > RealTime() then return end

		control.nextRefresh = RealTime() + REFRESH_INTERVAL
		control:SetSubtitle(L("scoreboard.players", player.GetCount(), game.MaxPlayers()))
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
