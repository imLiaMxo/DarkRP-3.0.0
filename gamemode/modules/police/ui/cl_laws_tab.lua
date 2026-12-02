local MODULE = DarkRP.Modules:Get("police")
local Police = DarkRP.Police

local UI = DarkRP.UI
local TAB_ORDER = 60
local NUMBER_WIDTH = 40

local function build(parent)
	local scroll = UI:Scroll(parent)

	scroll:Dock(FILL)

	for index, law in ipairs(Police:GetLaws()) do
		local row = UI:Row(scroll, nil, "surface")
		local number = UI:Label(row, index .. ".", "BodyBold", UI.colors.accentBright)

		number:Dock(LEFT)
		number:SetWide(UI:Scale(NUMBER_WIDTH))
		number:DockMargin(UI:Metric("padding"), 0, 0, 0)

		local text = UI:Label(row, law, "Body")

		text:Dock(FILL)
	end
end

UI.Menu:RegisterTab("laws", {
	title = "police.tab_laws",
	icon = "book",
	order = TAB_ORDER,
	build = build,
})

MODULE:On("LawsChanged", "refresh-laws-tab", function()
	if UI.Menu.selected ~= "laws" then return end

	UI.Menu:Refresh()
end)
