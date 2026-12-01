local UI = DarkRP.UI

local L = DarkRP.L
local Config = DarkRP.Config
local Services = DarkRP.Services
local SHOWCASE_COMMAND = "darkrp_ui_showcase"
local BRAND_HEIGHT = 150
local CREDIT_HEIGHT = 70
local NAV_ROW_HEIGHT = 64
local NAV_INSET = 30
local CARD_HEIGHT = 128
local AVATAR_SIZE = 116
local NAME_RISE = 30
local DETAIL_GAP = 26
local SCALE_MIN = 50
local SCALE_MAX = 150
local SCALE_DEFAULT = 100
local PERCENT = "%"
local DROPDOWN_GAP = 4

local BOUNDS = {
	sidebar = {37, 34, 266, 790},
	playerMenu = {340, 34, 583, 500},
	dropdown = {340, 568, 225, 40},
	input = {592, 568, 331, 40},
	buttons = {592, 640},
	contextMenu = {960, 34},
	tooltip = {1186, 100, 340, 170},
	settings = {960, 300, 660, 424},
}

local NAVIGATION = {
	{"home", "interface.dashboard_tab"},
	{"users", "showcase.players"},
	{"briefcase", "showcase.jobs"},
	{"cart", "showcase.shop"},
	{"gear", "showcase.settings"},
	{"headset", "showcase.support"},
	{"logout", "showcase.logout"},
}

local PLAYER_ACTIONS = {
	{"user", "showcase.view_profile"},
	{"mail", "showcase.send_message"},
	{"plus", "showcase.add_friend"},
	{"wrench", "showcase.open_actions"},
	{"flag", "showcase.report_player"},
}

local CONTEXT_OPTIONS = {
	{"copy", "showcase.copy_steamid"},
	{"mail", "showcase.send_message"},
	{"plus", "showcase.add_friend"},
	{"flag", "showcase.report_player"},
}

local SETTINGS_TABS = {
	{"audio", "volume", "showcase.audio"},
	{"graphics", "display", "showcase.graphics"},
	{"controls", "controller", "showcase.controls"},
	{"about", "info", "showcase.about"},
}

local JOBS = {"showcase.job_citizen", "showcase.job_police", "showcase.job_medic", "showcase.job_mechanic", "showcase.job_hitman"}

local root

local function place(panel, bounds)
	panel:SetPos(UI:Scale(bounds[1]), UI:Scale(bounds[2]))

	if not bounds[3] then return end

	panel:SetSize(UI:Scale(bounds[3]), UI:Scale(bounds[4]))
end

local function paintSurface(_, width, height)
	UI:Surface(0, 0, width, height, UI.colors.background)
end

local function buildSidebar()
	local panel = UI:Panel(root, false)
	local brand = UI:Panel(panel, false)
	local credit = UI:Panel(panel, false)

	place(panel, BOUNDS.sidebar)
	panel.Paint = paintSurface
	brand:Dock(TOP)
	brand:SetTall(UI:Scale(BRAND_HEIGHT))
	brand.Paint = UI.Menu.PaintBrand
	credit:Dock(BOTTOM)
	credit:SetTall(UI:Scale(CREDIT_HEIGHT))
	credit.Paint = UI.Menu.PaintCredit

	for index, entry in ipairs(NAVIGATION) do
		local row = UI:ListRow(panel, L(entry[2]), entry[1])

		row:SetTall(UI:Scale(NAV_ROW_HEIGHT))
		row:SetFlush(true)
		row:SetInset(UI:Scale(NAV_INSET))
		row:SetActive(index == 1)
		row.labelColor = UI.colors.muted
	end
end

local function buildPlayerCard(frame)
	local ply = LocalPlayer()
	local card = UI:Row(frame, UI:Scale(CARD_HEIGHT))
	local avatarSize = UI:Scale(AVATAR_SIZE)
	local inset = (card:GetTall() - avatarSize) / 2
	local avatar = UI:Avatar(card, ply, avatarSize)
	local playtime = L("showcase.playtime", L("showcase.playtime_value"))

	avatar:Dock(LEFT)
	avatar:DockMargin(inset, inset, 0, inset)
	card.Paint = function(_, _, height)
		local colors = UI.colors
		local x = avatarSize + inset + UI:Metric("padding") * 2
		local middle = height / 2
		local nameWidth = UI:TextSize(ply:Nick(), "Title")

		UI:Text(ply:Nick(), "Title", x, middle - UI:Scale(NAME_RISE), colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI:Badge(team.GetName(ply:Team()), "Body", x + nameWidth + UI:Metric("padding"), middle - UI:Scale(NAME_RISE), colors.raised, colors.text)
		UI:Text(L("interface.steamid", ply:SteamID64()), "Body", x, middle, colors.muted)
		UI:Text(playtime, "Body", x, middle + UI:Scale(DETAIL_GAP), colors.muted)
	end
end

local function buildPlayerMenu()
	local frame = vgui.Create("DarkRP.Frame", root)

	place(frame, BOUNDS.playerMenu)
	frame:SetHeading(L("showcase.player_menu"))
	buildPlayerCard(frame)
	UI:Divider(frame)

	for index, entry in ipairs(PLAYER_ACTIONS) do
		local row = UI:ListRow(frame, L(entry[2]), entry[1])

		row:SetActive(index == 1)
		row:SetChevron(index == 1)
	end

	frame:AddAction(L("interface.close"), function() root:Remove() end)
end

local function buildContextMenu()
	local menu = UI:ContextMenu()

	for _, entry in ipairs(CONTEXT_OPTIONS) do
		menu:AddOption(L(entry[2]), nil, entry[1])
	end

	menu:AddSpacer()
	menu:AddOption(L("showcase.open_profile"), nil, "user")
	menu:Pin(root, UI:Scale(BOUNDS.contextMenu[1]), UI:Scale(BOUNDS.contextMenu[2]))
end

local function buildTooltip()
	local panel = vgui.Create("Panel", root)
	local title = L("showcase.tooltip_title")
	local lines = UI:WrapTooltip(L("showcase.tooltip_text"))

	place(panel, BOUNDS.tooltip)
	panel.Paint = function()
		UI:PaintTooltip(0, 0, title, lines)
	end
end

local function buildGeneralSettings(parent)
	local gap = UI:Metric("gap")

	UI:Label(parent, L("showcase.language")):Dock(TOP)

	local language = UI:Dropdown(parent)

	language:Dock(TOP)
	language:DockMargin(0, gap, 0, gap * 2)
	language:AddChoice(L("showcase.english"), "en", true, "translate")
	UI:Label(parent, L("showcase.hud_scale")):Dock(TOP)

	local scale = UI:Slider(parent, SCALE_MIN, SCALE_MAX, SCALE_DEFAULT)

	scale:Dock(TOP)
	scale:DockMargin(0, 0, 0, gap)
	scale:SetSuffix(PERCENT)
	UI:Field(parent, L("showcase.show_notifications"), UI:Toggle(parent, true))
	UI:Field(parent, L("showcase.enable_blur"), UI:Toggle(parent, false))
end

local function buildSettings()
	local frame = vgui.Create("DarkRP.Frame", root)
	local tabs = UI:Tabs(frame)

	place(frame, BOUNDS.settings)
	frame:SetHeading(L("showcase.settings"))
	frame:SetIcon("gear")
	tabs:Dock(FILL)
	tabs:AddTab("general", L("showcase.general"), "gear", buildGeneralSettings)

	for _, entry in ipairs(SETTINGS_TABS) do
		tabs:AddTab(entry[1], L(entry[3]), entry[2], function(parent)
			UI:Label(parent, L("interface.none"), "Body", UI.colors.muted):Dock(TOP)
		end)
	end

	frame:AddAction(L("showcase.save"), nil, "primary")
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
		dropdown:AddChoice(L(phrase), phrase)
		list:AddOption(L(phrase)):SetActive(index == 1)
	end

	list:SetMinWidth(dropdown:GetWide())
	list:Pin(root, UI:Scale(bounds[1]), UI:Scale(bounds[2] + bounds[4] + DROPDOWN_GAP))
end

local function buildButtons()
	local x, y = UI:Scale(BOUNDS.buttons[1]), UI:Scale(BOUNDS.buttons[2])

	local buttons = {
		UI:Button(root, L("interface.confirm"), nil, "primary", "check"),
		UI:Button(root, L("interface.cancel"), nil, "default", "close"),
		UI:Button(root, L("showcase.options"), nil, "default", "gear"),
	}

	for _, button in ipairs(buttons) do
		button:SizeToLabel()
		button:SetPos(x, y)
		x = x + button:GetWide() + UI:Metric("gap")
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
	buildSidebar()
	buildPlayerMenu()
	buildContextMenu()
	buildTooltip()
	buildSettings()
	buildInputs()
	buildButtons()
	pushToasts()
end

concommand.Add(SHOWCASE_COMMAND, function()
	UI:OpenShowcase()
end)
