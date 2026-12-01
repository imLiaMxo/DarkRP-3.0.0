local Business = DarkRP.Business

local UI = DarkRP.UI
local L = DarkRP.L
local TAB_ORDER = 30
local CONSOLE_COMMAND = "darkrp"

local function build(parent)
	local name = Business:NameOf(LocalPlayer())

	if name then
		UI:Label(parent, name, "Title"):Dock(TOP)

		local info = UI:Button(parent, L("business.interact_info"), function()
			RunConsoleCommand(CONSOLE_COMMAND, "business", "info")
		end)

		info:Dock(TOP)
		info:DockMargin(0, UI:Metric("gap"), 0, 0)

		return
	end

	local hint = UI:Label(parent, L("business.tab_none"), "Body", UI.colors.muted)

	hint:Dock(TOP)
	hint:DockMargin(0, 0, 0, UI:Metric("gap"))

	local create = UI:Button(parent, L("business.tab_create"), function()
		UI:Prompt({
			title = L("business.tab_create"),
			label = L("business.tab_name"),
			onSubmit = function(text)
				RunConsoleCommand(CONSOLE_COMMAND, "business", "create", text)
			end,
		})
	end, "primary")

	create:Dock(TOP)
end

UI.Menu:RegisterTab("business", {
	title = "business.tab",
	icon = "building",
	order = TAB_ORDER,
	build = build,
})
