local MODULE = DarkRP.Modules:Get("interface")
local UI = DarkRP.UI

local L = DarkRP.L
local Lang = DarkRP.Lang
local Net = DarkRP.Net
local TAB_ORDER = 800
local ROW_HEIGHT = 52
local ROW_NUDGE = 1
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
		local row = UI:Row(listPanel, UI:Scale(ROW_HEIGHT), "raised")
		local usage, description = command.usage, describe(command)

		row:DockMargin(0, 0, 0, UI:Metric("gap") / 2)
		row.PaintOver = function(_, _, height)
			local colors = UI.colors
			local padding = UI:Metric("padding")
			local middle = height / 2 + UI:Scale(ROW_NUDGE)

			UI:Text(usage, "BodyBold", padding, middle, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			UI:Text(description, "Small", padding, middle, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end
end

local function build(parent)
	local section = UI:Section(parent, L("interface.commands_tab"), "terminal")

	section:Dock(FILL)
	section:SetInfo(L("interface.commands_hint"))
	listPanel = UI:Scroll(section)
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
