local UI = DarkRP.UI

local L = DarkRP.L
local Config = DarkRP.Config
local Services = DarkRP.Services
local SHOWCASE_COMMAND = "darkrp_ui_showcase"
local NAV_PADDING = 8
local CARD_HEIGHT = 84
local AVATAR_SIZE = 56
local NAME_NUDGE = 3
local SCALE_MIN = 50
local SCALE_MAX = 150
local SCALE_DEFAULT = 100
local PERCENT = "%"
local DROPDOWN_GAP = 4
local BUTTON_ROW_GAP = 46
local PROGRESS_HEIGHT = 8
local PROGRESS_FRACTION = 0.62
local BADGE_ROW = 30

local BOUNDS = {
	navigation = {40, 40, 246, 388},
	playerMenu = {320, 40, 560, 452},
	dropdown = {320, 524, 240, 36},
	input = {580, 524, 300, 36},
	buttons = {580, 580},
	status = {40, 452, 246, 124},
	contextMenu = {912, 40},
	tooltip = {1140, 56, 320, 120},
	settings = {912, 260, 690, 420},
}

local NAVIGATION = {
	{category = "showcase.menu"},
	{"home", "interface.dashboard_tab"},
	{"users", "showcase.players", "showcase.players_online"},
	{"briefcase", "showcase.jobs"},
	{"cart", "showcase.shop"},
	{category = "showcase.account"},
	{"gear", "showcase.settings"},
	{"headset", "showcase.support"},
	{"logout", "showcase.logout"},
}

local PLAYER_ACTIONS = {
	{"user", "showcase.view_profile"},
	{"mail", "showcase.send_message"},
	{"user_plus", "showcase.add_friend"},
	{"wrench", "showcase.open_actions"},
}

local CONTEXT_OPTIONS = {
	{"copy", "showcase.copy_steamid"},
	{"mail", "showcase.send_message"},
	{"user_plus", "showcase.add_friend"},
	{"user", "showcase.open_profile"},
}

local SETTINGS_TABS = {
	{"audio", "volume", "showcase.audio"},
	{"graphics", "display", "showcase.graphics"},
	{"controls", "controller", "showcase.controls"},
	{"about", "info", "showcase.about"},
}

local BUTTON_ROWS = {
	{
		{"interface.confirm", "solid", "check"},
		{"interface.cancel", "default", "close"},
		{"showcase.options", "ghost", "gear"},
	},
	{
		{"showcase.accept", "primary", "check"},
		{"showcase.buy", "success", "cart"},
		{"showcase.delete", "danger", "trash"},
	},
}

local JOBS = {"showcase.job_citizen", "showcase.job_police", "showcase.job_medic", "showcase.job_mechanic", "showcase.job_hitman"}
local BADGES = {{"showcase.badge_stock", "success"}, {"showcase.badge_illegal", "danger"}, {"showcase.badge_new", "info"}}

local root

local function place(panel, bounds)
	panel:SetPos(UI:Scale(bounds[1]), UI:Scale(bounds[2]))

	if not bounds[3] then return end

	panel:SetSize(UI:Scale(bounds[3]), UI:Scale(bounds[4]))
end

local function paintWindow(_, width, height)
	UI:Surface(0, 0, width, height, UI.colors.surface)
end

local function buildNavigation()
	local panel = UI:Panel(root, false)
	local nav = UI:Nav(panel)
	local inset = UI:Scale(NAV_PADDING)

	place(panel, BOUNDS.navigation)
	panel.Paint = paintWindow
	panel:DockPadding(inset, 0, inset, inset)
	nav:Dock(FILL)

	for _, entry in ipairs(NAVIGATION) do
		if entry.category then
			nav:AddCategory(L(entry.category))
		else
			nav:AddItem(entry[2], L(entry[2]), entry[1]):SetDetail(entry[3] and L(entry[3]) or nil)
		end
	end

	nav:Select("interface.dashboard_tab", true)
end

local function buildPlayerCard(frame)
	local ply = LocalPlayer()
	local height = UI:Scale(CARD_HEIGHT)
	local avatarSize = UI:Scale(AVATAR_SIZE)
	local padding = UI:Metric("padding")
	local card = UI:Row(frame, height, "surface")
	local avatar = UI:Avatar(card, ply, avatarSize)
	local playtime = L("showcase.playtime", L("showcase.playtime_value"))
	local steamId = L("interface.steamid", ply:SteamID64())

	avatar:SetPos(padding, (height - avatarSize) / 2)
	card:DockMargin(0, 0, 0, padding)
	card.PaintOver = function(_, width)
		local colors = UI.colors
		local x = padding * 2 + avatarSize
		local middle = height / 2
		local nameWidth = UI:TextSize(ply:Nick(), "Heading")

		UI:Text(ply:Nick(), "Heading", x, middle - UI:Scale(NAME_NUDGE), colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		UI:Badge(string.upper(team.GetName(ply:Team())), x + nameWidth + UI:Metric("gap"), middle - UI:Metric("gap") - UI:Scale(NAME_NUDGE), team.GetColor(ply:Team()))
		UI:Text(steamId, "Small", x, middle + UI:Scale(NAME_NUDGE), colors.muted)
		UI:Text(playtime, "Small", width - padding, middle + UI:Scale(NAME_NUDGE), colors.faint, TEXT_ALIGN_RIGHT)
	end
end

local function buildPlayerMenu()
	local frame = vgui.Create("DarkRP.Frame", root)

	place(frame, BOUNDS.playerMenu)
	frame:SetHeading(L("showcase.player_menu"))
	frame:SetSubtitle(LocalPlayer():Nick())
	frame:SetIcon("user")
	buildPlayerCard(frame)

	for index, entry in ipairs(PLAYER_ACTIONS) do
		local row = UI:ListRow(frame, L(entry[2]), entry[1])

		row:SetActive(index == 1)
		row:SetChevron(true)
		row:DockMargin(0, 0, 0, UI:Metric("gap") / 2)
	end

	UI:ListRow(frame, L("showcase.report_player"), "flag"):SetColor(UI.colors.danger)
	frame:AddAction(L("interface.close"), function() root:Remove() end)
end

local function buildContextMenu()
	local menu = UI:ContextMenu()

	for _, entry in ipairs(CONTEXT_OPTIONS) do
		menu:AddOption(L(entry[2]), nil, entry[1])
	end

	menu:AddSpacer()
	menu:AddOption(L("showcase.report_player"), nil, "flag"):SetColor(UI.colors.danger)
	menu:Pin(root, UI:Scale(BOUNDS.contextMenu[1]), UI:Scale(BOUNDS.contextMenu[2]))
end

local function buildTooltip()
	local panel = vgui.Create("Panel", root)
	local title = L("showcase.tooltip_title")
	local lines = UI:WrapTooltip(L("showcase.tooltip_text"))

	place(panel, BOUNDS.tooltip)
	panel:NoClipping(true)
	panel.Paint = function()
		UI:PaintTooltip(0, 0, title, lines)
	end
end

local function buildGeneralSettings(parent)
	local gap = UI:Metric("gap")

	UI:CaptionLabel(parent, L("showcase.language")):DockMargin(0, 0, 0, gap)

	local language = UI:Dropdown(parent)

	language:Dock(TOP)
	language:DockMargin(0, 0, 0, gap * 2)
	language:AddChoice(L("showcase.english"), "en", true, "translate")
	UI:CaptionLabel(parent, L("showcase.hud_scale")):DockMargin(0, 0, 0, gap)

	local scale = UI:Slider(parent, SCALE_MIN, SCALE_MAX, SCALE_DEFAULT)

	scale:Dock(TOP)
	scale:DockMargin(0, 0, 0, gap * 2)
	scale:SetSuffix(PERCENT)
	UI:Field(parent, L("showcase.show_notifications"), UI:Toggle(parent, true))
	UI:Field(parent, L("showcase.enable_blur"), UI:Toggle(parent, false))
end

local function buildSettings()
	local frame = vgui.Create("DarkRP.Frame", root)
	local tabs = UI:Tabs(frame)

	place(frame, BOUNDS.settings)
	frame:SetHeading(L("showcase.settings"))
	frame:SetSubtitle(L("showcase.general"))
	frame:SetIcon("gear")
	tabs:Dock(FILL)
	tabs:AddTab("general", L("showcase.general"), "sliders", buildGeneralSettings)

	for _, entry in ipairs(SETTINGS_TABS) do
		tabs:AddTab(entry[1], L(entry[3]), entry[2], function(parent)
			UI:Label(parent, L("interface.none"), "Body", UI.colors.muted):Dock(TOP)
		end)
	end

	frame:AddAction(L("showcase.save"), nil, "solid")
	frame:AddAction(L("showcase.reset"))
end

local function buildInputs()
	local dropdown = UI:Dropdown(root, L("showcase.select_job"))
	local entry = UI:TextEntry(root, L("showcase.message_placeholder"), "edit")
	local list = UI:ContextMenu()
	local bounds = BOUNDS.dropdown

	place(dropdown, bounds)
	place(entry, BOUNDS.input)
	entry:SetAction("send", function(control) control:SetText("") end)

	for index, phrase in ipairs(JOBS) do
		local row = list:AddOption(L(phrase))

		dropdown:AddChoice(L(phrase), phrase)
		row:SetCheckable(true)
		row:SetActive(index == 1)
	end

	list:SetMinWidth(dropdown:GetWide())
	list:Pin(root, UI:Scale(bounds[1]), UI:Scale(bounds[2] + bounds[4] + DROPDOWN_GAP))
end

local function buildButtons()
	local left, y = UI:Scale(BOUNDS.buttons[1]), UI:Scale(BOUNDS.buttons[2])

	for _, row in ipairs(BUTTON_ROWS) do
		local x = left

		for _, entry in ipairs(row) do
			local button = UI:Button(root, L(entry[1]), nil, entry[2], entry[3])

			button:SizeToLabel()
			button:SetPos(x, y)
			x = x + button:GetWide() + UI:Metric("gap")
		end

		y = y + UI:Scale(BUTTON_ROW_GAP)
	end
end

local function buildStatus()
	local section = UI:Section(root, L("showcase.shipment"), "box")
	local label = L("showcase.delivery")

	place(section, BOUNDS.status)
	section:SetInfo(L("showcase.shipment_info"))
	section.PaintOver = function(_, width, height)
		local colors = UI.colors
		local padding = UI:Metric("padding")
		local barY = height - padding - UI:Scale(PROGRESS_HEIGHT)
		local x = padding

		for _, badge in ipairs(BADGES) do
			x = x + UI:Badge(L(badge[1]), x, barY - UI:Scale(BADGE_ROW), colors[badge[2]]) + UI:Metric("gap") / 2
		end

		UI:Bar(padding, barY, width - padding * 2, UI:Scale(PROGRESS_HEIGHT), PROGRESS_FRACTION, colors.accent)
		UI:Caption(string.upper(label), width - padding, barY - UI:Scale(BADGE_ROW), colors.faint, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

local function pushToasts()
	local notify = Services:Get("Notify")
	if not notify then return end

	notify:Push({type = "info", title = L("showcase.info_title"), text = L("showcase.info_text", Config:Get("interface.serverName"))})
	notify:Push({type = "success", title = L("showcase.success_title"), text = L("showcase.success_text")})
end

function UI:OpenShowcase()
	if IsValid(root) then
		root:Remove()

		return
	end

	root = vgui.Create("EditablePanel")
	root:SetSize(self:ScreenSize())
	root:MakePopup()
	buildNavigation()
	buildPlayerMenu()
	buildContextMenu()
	buildTooltip()
	buildSettings()
	buildInputs()
	buildButtons()
	buildStatus()
	pushToasts()
end

concommand.Add(SHOWCASE_COMMAND, function()
	UI:OpenShowcase()
end)
