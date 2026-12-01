local MODULE = DarkRP.Modules:Get("interface")
local UI = DarkRP.UI

local L = DarkRP.L
local Lang = DarkRP.Lang
local Net = DarkRP.Net
local TAB_ORDER = 800
local ROW_HEIGHT = 58
local HELP_BIND = "gm_showhelp"

local commands = {}
local listPanel

local function describe(command)
	local description = command.description

	return Lang:Has(description) and L(description) or description
end

local function populate()
	if not IsValid(listPanel) then return end

	listPanel:Clear()

	for _, command in ipairs(commands) do
		local row = UI:Row(listPanel, UI:Scale(ROW_HEIGHT), "surface")
		local usage, description = command.usage, describe(command)

		row.Paint = function(_, width, height)
			local padding = UI:Metric("padding")
			local iconSize = UI:Metric("iconSize")
			local x = padding * 2 + iconSize

			UI:Box(0, 0, width, height, UI.colors.surface)
			UI:Icon("terminal", padding, height / 2, iconSize, UI.colors.accentBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			UI:Text(usage, "BodyBold", x, height / 2, UI.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			UI:Text(description, "Small", x, height / 2, UI.colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end
end

local function build(parent)
	local hint = UI:Label(parent, L("interface.commands_hint"), "Body", UI.colors.muted)

	hint:Dock(TOP)
	hint:DockMargin(0, 0, 0, UI:Metric("padding"))
	listPanel = UI:Scroll(parent)
	listPanel:Dock(FILL)
	populate()
	Net:SendToServer("core/commands-request")
end

MODULE:Receive("core/commands", function(list)
	commands = list
	populate()
end)

UI.Menu:RegisterTab("commands", {
	title = "interface.commands_tab",
	icon = "terminal",
	order = TAB_ORDER,
	build = build,
})

UI:OnBind(HELP_BIND, "open-commands", function()
	UI.Menu:Open("commands")
end)
