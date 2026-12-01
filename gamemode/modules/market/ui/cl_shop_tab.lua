local Market = DarkRP.Market

local UI = DarkRP.UI
local L = DarkRP.L
local Lang = DarkRP.Lang
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local TAB_ORDER = 20
local ROW_HEIGHT = 56
local BUY_WIDTH = 110
local CATEGORY_PREFIX = "market.category."

local function categoryTitle(category)
	local phrase = CATEGORY_PREFIX .. category

	return Lang:Has(phrase) and L(phrase) or category
end

local function priceLabel(entry)
	local minor = Currency:ToMinor(Market:GetPrice(entry, LocalPlayer())) or 0
	return L("market.price", Currency:Format(minor + Economy:TaxOn("sales", minor)))
end

local function description(entry)
	local text = entry.description
	if not text then return nil end

	return Lang:Has(text) and L(text) or text
end

local function addEntry(parent, entry)
	local row = UI:Row(parent, UI:Scale(ROW_HEIGHT), "surface")
	local name, detail = Market:GetName(entry), description(entry)

	local buy = UI:Button(row, L("market.buy"), function()
		Market:RequestBuy(entry.id)
	end, "primary")

	buy:Dock(RIGHT)
	buy:SetWide(UI:Scale(BUY_WIDTH))
	buy:DockMargin(UI:Metric("gap"), UI:Metric("gap"), UI:Metric("gap"), UI:Metric("gap"))

	row.Paint = function(_, width, height)
		local padding = UI:Metric("padding")
		local priceX = width - UI:Scale(BUY_WIDTH) - padding * 2

		UI:Box(0, 0, width, height, UI.colors.surface)
		UI:Text(name, "BodyBold", padding, detail and padding / 2 or height / 2, UI.colors.text, TEXT_ALIGN_LEFT, detail and TEXT_ALIGN_TOP or TEXT_ALIGN_CENTER)
		UI:Text(priceLabel(entry), "Body", priceX, height / 2, UI.colors.money, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		if detail then
			UI:Text(detail, "Small", padding, height - padding / 2, UI.colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		end
	end
end

local function build(parent)
	local scroll = UI:Scroll(parent)
	local current

	scroll:Dock(FILL)

	for _, entry in ipairs(Market:Visible(LocalPlayer())) do
		if entry.category ~= current then
			current = entry.category

			local heading = UI:Label(scroll, categoryTitle(current), "Heading", UI.colors.accent)

			heading:Dock(TOP)
			heading:DockMargin(0, UI:Metric("gap"), 0, UI:Metric("gap"))
		end

		addEntry(scroll, entry)
	end
end

UI.Menu:RegisterTab("shop", {
	title = "market.tab",
	icon = "cart",
	order = TAB_ORDER,
	build = build,
})
