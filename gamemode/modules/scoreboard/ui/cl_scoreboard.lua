local MODULE = DarkRP.Modules:Get("scoreboard")

local UI = DarkRP.UI
local L = DarkRP.L
local Config = DarkRP.Config
local Permissions = DarkRP.Permissions
local BOARD_WIDTH = 760
local BOARD_HEIGHT = 0.7
local HEADER_HEIGHT = 64
local ROW_HEIGHT = 34
local TEAM_HEIGHT = 28
local ACCENT_WIDTH = 4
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
	local menu = DermaMenu()

	menu:AddOption(L("scoreboard.copy_steamid"), function()
		SetClipboardText(ply:SteamID())
	end)

	menu:AddOption(L("scoreboard.open_profile"), function()
		ply:ShowProfile()
	end)

	menu:Open()
end

local function addTeamHeader(parent, teamIndex)
	local header = UI:Row(parent, UI:Scale(TEAM_HEIGHT), false)
	local color = team.GetColor(teamIndex)
	local name = team.GetName(teamIndex)

	header.Paint = function(_, width, height)
		UI:Box(0, 0, UI:Scale(ACCENT_WIDTH), height, color, 0)
		UI:Text(name, "BodyBold", UI:Metric("padding"), height / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function addPlayerRow(parent, ply)
	local row = vgui.Create("DButton", parent)

	row:SetText("")
	row:Dock(TOP)
	row:SetTall(UI:Scale(ROW_HEIGHT))
	row:DockMargin(0, 0, 0, UI:Scale(ROW_GAP))
	row.DoRightClick = function() openPlayerMenu(ply) end
	row.DoClick = row.DoRightClick

	row.Paint = function(control, width, height)
		if not IsValid(ply) then return end

		local padding = UI:Metric("padding")
		local label, color = groupLabel(ply)

		UI:Box(0, 0, width, height, control:IsHovered() and UI.colors.hover or UI.colors.surface)
		UI:Text(ply:Nick(), "Body", padding, height / 2, UI.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if label then
			UI:Text(label, "Small", width / 2, height / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		UI:Text(L("scoreboard.ping", ply:Ping()), "Small", width - padding, height / 2, UI.colors.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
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
	local panel = vgui.Create("DarkRP.Panel")

	panel:SetFill("background")
	panel:SetSize(UI:Scale(BOARD_WIDTH), screenHeight * BOARD_HEIGHT)
	panel:Center()
	panel:DockPadding(UI:Metric("padding"), UI:Scale(HEADER_HEIGHT), UI:Metric("padding"), UI:Metric("padding"))

	panel.PaintOver = function(_, width)
		local padding = UI:Metric("padding")
		local count = L("scoreboard.players", player.GetCount(), game.MaxPlayers())

		UI:Text(Config:Get("interface.serverName"), "Title", padding, padding)
		UI:Text(count, "Body", width - padding, padding, UI.colors.muted, TEXT_ALIGN_RIGHT)
	end

	panel.list = UI:Scroll(panel)
	panel.list:Dock(FILL)
	panel.nextRefresh = 0

	panel.Think = function(control)
		if control.nextRefresh > RealTime() then return end

		control.nextRefresh = RealTime() + REFRESH_INTERVAL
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
