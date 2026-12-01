local UI = DarkRP.UI

local L = DarkRP.L
local Services = DarkRP.Services
local Vars = DarkRP.Vars
local RealTime = RealTime
local TAB_ID = "dashboard"
local TAB_ORDER = 0
local CARD_HEIGHT = 124
local AVATAR_SIZE = 92
local TILE_HEIGHT = 92
local TILE_ICON_SIZE = 48
local TILE_ICON_SCALE = 0.5
local BADGE_RISE = 15
local REFRESH_INTERVAL = 1
local COUNT_FORMAT = "%d / %d"

local function walletText()
	local currency = Services:Get("Currency")
	local money = Vars:Get(LocalPlayer(), "money")
	if not currency or not money then return "" end

	return currency:Format(money)
end

local function jobText()
	return team.GetName(LocalPlayer():Team())
end

local function playersText()
	return string.format(COUNT_FORMAT, player.GetCount(), game.MaxPlayers())
end

local TILES = {
	{icon = "users", label = "interface.dashboard_players", value = playersText},
	{icon = "briefcase", label = "interface.dashboard_job", value = jobText},
	{icon = "wallet", label = "interface.dashboard_wallet", value = walletText},
}

local function addCard(parent)
	local ply = LocalPlayer()
	local padding = UI:Metric("padding")
	local card = UI:Row(parent, UI:Scale(CARD_HEIGHT), "surface")
	local avatarSize = UI:Scale(AVATAR_SIZE)
	local inset = (card:GetTall() - avatarSize) / 2
	local avatar = UI:Avatar(card, ply, avatarSize)
	local welcome = L("interface.dashboard_welcome", ply:Nick())
	local steamId = L("interface.steamid", ply:SteamID())

	avatar:Dock(LEFT)
	avatar:DockMargin(inset, inset, 0, inset)
	card:DockMargin(0, 0, 0, padding)
	card.Paint = function(_, width, height)
		local colors = UI.colors
		local x = inset * 2 + avatarSize
		local nameWidth = UI:TextSize(welcome, "Title")

		UI:Box(0, 0, width, height, colors.surface)
		UI:Text(welcome, "Title", x, height / 2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		UI:Badge(jobText(), "Small", x + nameWidth + padding, height / 2 - UI:Scale(BADGE_RISE), colors.raised, colors.text)
		UI:Text(steamId, "Body", x, height / 2 + UI:Metric("gap") / 2, colors.muted)
	end
end

local function addTile(parent, tile)
	local panel = UI:Panel(parent, "surface")
	local label = L(tile.label)
	local value, refreshAt = "", 0

	panel.Think = function()
		local now = RealTime()
		if now < refreshAt then return end

		refreshAt = now + REFRESH_INTERVAL
		value = tile.value()
	end

	panel.Paint = function(_, width, height)
		local colors = UI.colors
		local padding = UI:Metric("padding")
		local disc = UI:Scale(TILE_ICON_SIZE)
		local x = padding * 2 + disc

		UI:Box(0, 0, width, height, colors.surface)
		UI:Circle(padding + disc / 2, height / 2, disc, colors.accent)
		UI:Icon(tile.icon, padding + disc / 2, height / 2, disc * TILE_ICON_SCALE, colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		UI:Text(label, "Small", x, height / 2, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		UI:Text(value, "Heading", x, height / 2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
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
	local heading = UI:Row(parent, UI:Metric("rowHeight"))
	local scroll = UI:Scroll(parent)
	local title = L("interface.dashboard_shortcuts")

	heading.Paint = function(_, _, height)
		UI:Heading(title, 0, 0, height)
	end

	scroll:Dock(FILL)

	for _, definition in ipairs(UI.Menu:VisibleTabs()) do
		if definition.id ~= TAB_ID then
			local row = UI:ListRow(scroll, L(definition.title), definition.icon, function() UI.Menu:Select(definition.id) end)

			row:SetChevron(true)
			row:DockMargin(0, 0, 0, UI:Metric("gap") / 2)
		end
	end
end

local function build(parent)
	addCard(parent)
	addTiles(parent)
	addShortcuts(parent)
end

UI.Menu:RegisterTab(TAB_ID, {
	title = "interface.dashboard_tab",
	icon = "home",
	order = TAB_ORDER,
	build = build,
})
