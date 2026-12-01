local MODULE = DarkRP.Modules:Get("business")
local Business = DarkRP.Business

local UI = DarkRP.UI
local L = DarkRP.L
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local FRAME_WIDTH = 560
local FRAME_HEIGHT = 560
local ROW_HEIGHT = 52
local BUY_WIDTH = 100

local frame

local function itemName(itemId)
	local items = DarkRP.Services:Get("Items")

	return items and items:GetName(itemId) or itemId
end

local function addListing(parent, view, listing)
	local row = UI:Row(parent, UI:Scale(ROW_HEIGHT), "surface")
	local name = itemName(listing.item)
	local total = Currency:Format(listing.price + Economy:TaxOn("sales", listing.price))

	local buy = UI:Button(row, L("business.shop_buy"), function()
		Business:RequestBuy(view.shop, listing.item)
	end, "primary")

	buy:Dock(RIGHT)
	buy:SetWide(UI:Scale(BUY_WIDTH))
	buy:DockMargin(UI:Metric("gap"), UI:Metric("gap"), UI:Metric("gap"), UI:Metric("gap"))

	row.Paint = function(_, width, height)
		local padding = UI:Metric("padding")
		local priceX = width - UI:Scale(BUY_WIDTH) - padding * 2

		UI:Card(0, 0, width, height, UI.colors.raised, UI.colors.border)
		UI:Text(name, "BodyBold", padding, padding / 2)
		UI:Text(L("business.shop_stock", listing.amount), "Small", padding, height - padding / 2, UI.colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		UI:Text(total, "Body", priceX, height / 2, UI.colors.money, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

local function addHeader(parent, text, color)
	local label = UI:Label(parent, text, "Body", color or UI.colors.muted)

	label:Dock(TOP)
	label:DockMargin(0, 0, 0, UI:Metric("gap"))
end

local function show(view)
	if IsValid(frame) then
		frame:Close()
	end

	frame = UI:Frame(L("business.shop_title", view.name), FRAME_WIDTH, FRAME_HEIGHT, "shop")

	if view.description ~= "" then
		addHeader(frame, view.description, UI.colors.text)
	end

	addHeader(frame, L("business.shop_owner", view.owner))
	addHeader(frame, L("business.shop_staff", view.staff))

	local scroll = UI:Scroll(frame)

	scroll:Dock(FILL)

	if #view.listings == 0 then
		addHeader(scroll, L("business.shop_empty"))
	end

	for _, listing in ipairs(view.listings) do
		addListing(scroll, view, listing)
	end
end

MODULE:On("BusinessShopReceived", "show-shop", show)
