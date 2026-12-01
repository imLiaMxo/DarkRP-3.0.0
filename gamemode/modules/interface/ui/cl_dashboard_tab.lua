local UI = DarkRP.UI

local L = DarkRP.L
local Services = DarkRP.Services
local Vars = DarkRP.Vars
local RealTime = RealTime
local TAB_ID = "dashboard"
local TAB_ORDER = 0
local PROFILE_HEIGHT = 92
local AVATAR_SIZE = 56
local CARD_PADDING = 18
local TILE_HEIGHT = 88
local TILE_PADDING = 16
local TILE_ICON_SIZE = 16
local NAME_NUDGE = 4
local GLOW_SCALE = 3
local GLOW_ALPHA = 26
local GLOW_OFFSET = 0.6
local REFRESH_INTERVAL = 1
local COUNT_FORMAT = "%d / %d"

local glowColor = Color(0, 0, 0, 0)

local function walletText()
	local currency = Services:Get("Currency")
	local money = Vars:Get(LocalPlayer(), "money")
	if not currency or not money then return "" end

	return currency:Format(money)
end

local function jobText()
	return team.GetName(LocalPlayer():Team())
end

local function playtimeText()
	local playerData = Services:Get("PlayerData")
	if not playerData then return "" end

	return DarkRP.Util.FormatDuration(playerData:GetPlaytime(LocalPlayer()))
end

local function playersText()
	return string.format(COUNT_FORMAT, player.GetCount(), game.MaxPlayers())
end

local TILES = {
	{icon = "users", label = "interface.dashboard_players", value = playersText},
	{icon = "briefcase", label = "interface.dashboard_job", value = jobText},
	{icon = "wallet", label = "interface.dashboard_wallet", value = walletText, color = "money"},
	{icon = "clock", label = "interface.dashboard_playtime", value = playtimeText},
}

local function addProfile(parent)
	local ply = LocalPlayer()
	local padding = UI:Scale(CARD_PADDING)
	local height = UI:Scale(PROFILE_HEIGHT)
	local avatarSize = UI:Scale(AVATAR_SIZE)
	local card = UI:Row(parent, height, "surface")
	local avatar = UI:Avatar(card, ply, avatarSize)
	local welcome = string.upper(L("interface.dashboard_welcome"))
	local steamId = ply:SteamID()

	avatar:SetPos(padding, (height - avatarSize) / 2)
	card:SetRadius(UI:Metric("radiusLarge"))
	card:DockMargin(0, 0, 0, UI:Metric("padding"))
	card.PaintOver = function(_, width)
		local colors = UI.colors
		local teamColor = team.GetColor(ply:Team())
		local x = padding * 2 + avatarSize
		local middle = height / 2
		local glow = height * GLOW_SCALE
		local job = string.upper(jobText())
		local badgeWidth = UI:BadgeSize(job)

		UI:Glow(width - glow * GLOW_OFFSET, middle - glow / 2, glow, glow, UI:Tint(glowColor, teamColor, GLOW_ALPHA))
		UI:Caption(welcome, x, middle - UI:Scale(NAME_NUDGE), colors.faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		UI:Text(ply:Nick(), "Title", x, middle - UI:Scale(NAME_NUDGE), colors.text)
		UI:Badge(job, width - padding - badgeWidth, middle - UI:Metric("gap") - UI:Scale(NAME_NUDGE), teamColor)
		UI:Text(steamId, "Small", width - padding, middle + UI:Metric("gap"), colors.muted, TEXT_ALIGN_RIGHT)
	end
end

local function addTile(parent, tile)
	local panel = UI:Panel(parent, "surface")
	local label = string.upper(L(tile.label))
	local value, refreshAt = "", 0

	panel:SetRadius(UI:Metric("radiusLarge"))
	panel.Think = function()
		local now = RealTime()
		if now < refreshAt then return end

		refreshAt = now + REFRESH_INTERVAL
		value = tile.value()
	end

	panel.PaintOver = function(_, width, height)
		local colors = UI.colors
		local padding = UI:Scale(TILE_PADDING)

		UI:Caption(label, padding, padding)
		UI:Icon(tile.icon, width - padding, padding, UI:Scale(TILE_ICON_SIZE), colors.faint, TEXT_ALIGN_RIGHT)
		UI:Text(value, "Title", padding, height - padding, tile.color and colors[tile.color] or colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	return panel
end

local function addTiles(parent)
	local row = UI:Row(parent, UI:Scale(TILE_HEIGHT))
	local gap = UI:Metric("padding")
	local tiles = {}

	for index, tile in ipairs(TILES) do
		tiles[index] = addTile(row, tile)
	end

	row:DockMargin(0, 0, 0, gap)
	row.PerformLayout = function(_, width, height)
		local tileWidth = (width - gap * (#tiles - 1)) / #tiles

		for index, tile in ipairs(tiles) do
			tile:SetPos((index - 1) * (tileWidth + gap), 0)
			tile:SetSize(tileWidth, height)
		end
	end
end

local function addShortcuts(parent)
	local section = UI:Section(parent, L("interface.dashboard_shortcuts"), "lightning")
	local scroll = UI:Scroll(section)

	section:Dock(FILL)
	scroll:Dock(FILL)

	for _, definition in ipairs(UI.Menu:VisibleTabs()) do
		if definition.id ~= TAB_ID then
			UI:ActionRow(scroll, L(definition.title), definition.icon, function() UI.Menu:Select(definition.id) end)
		end
	end
end

local function build(parent)
	addProfile(parent)
	addTiles(parent)
	addShortcuts(parent)
end

UI.Menu:RegisterTab(TAB_ID, {
	title = "interface.dashboard_tab",
	icon = "home",
	order = TAB_ORDER,
	build = build,
})
