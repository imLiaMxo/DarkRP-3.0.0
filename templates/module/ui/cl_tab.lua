local Example = DarkRP.Example

local UI = DarkRP.UI
local L = DarkRP.L
local TAB_ORDER = 500

local function build(parent)
	local label = UI:Label(parent, "", "Heading")

	label:Dock(TOP)
	label.Think = function(control)
		control:SetText(L("example.total", Example:GetTotal()))
	end
end

UI.Menu:RegisterTab("example", {
	title = "example.tab",
	icon = "star",
	order = TAB_ORDER,
	build = build,
})
