local MODULE = DarkRP.Modules:Get("trading")
local Trading = DarkRP.Trading

local UI = DarkRP.UI
local L = DarkRP.L
local Items = DarkRP.Items
local Inventory = DarkRP.Inventory
local Currency = DarkRP.Currency
local FRAME_WIDTH = 960
local FRAME_HEIGHT = 600
local COLUMN_WIDTH = 300
local FOOTER_HEIGHT = 44
local BUTTON_WIDTH = 170

local panel = {}

local function lineLabel(line)
	local label = Items:GetName(line.item)

	if line.amount > 1 then
		label = label .. " x" .. line.amount
	end

	if line.serial ~= "" then
		label = label .. "  " .. line.serial
	end

	return label
end

local function addHeading(parent, text)
	local heading = UI:Label(parent, text, "Heading", UI.colors.accent)

	heading:Dock(TOP)
	heading:DockMargin(0, 0, 0, UI:Metric("gap"))

	return heading
end

local function buildOffer(parent, title, side, removable)
	parent:Clear()
	addHeading(parent, title)

	local money = UI:Label(parent, L("trading.money", Currency:Format(side.money)), "BodyBold", UI.colors.money)

	money:Dock(TOP)
	money:DockMargin(0, 0, 0, UI:Metric("gap"))

	for _, line in ipairs(side.lines) do
		local button = UI:Button(parent, lineLabel(line), function()
			if not removable then return end

			Trading:RequestItem(line.slot, 0)
		end)

		button:Dock(TOP)
		button:DockMargin(0, 0, 0, UI:Metric("gap"))
	end

	local status = side.confirmed and "trading.confirmed" or (side.ready and "trading.ready" or "trading.not_ready")
	local label = UI:Label(parent, L(status), "Body", side.ready and UI.colors.success or UI.colors.muted)

	label:Dock(BOTTOM)
end

local function offerStack(slot, record)
	if record.amount <= 1 then
		Trading:RequestItem(slot, 1)

		return
	end

	UI:Prompt({
		title = L("trading.amount_title"),
		label = L("interface.amount"),
		numeric = true,
		default = tostring(record.amount),
		onSubmit = function(text)
			local amount = math.Clamp(math.floor(tonumber(text) or 0), 1, record.amount)

			Trading:RequestItem(slot, amount)
		end,
	})
end

local function buildInventory(parent)
	parent:Clear()
	addHeading(parent, L("trading.your_items"))

	local view = Inventory:GetOwn()
	if not view then return end

	for slot = 1, view.slots do
		local record = view.items[slot]
		local definition = record and Items:Get(record.item)

		if definition and definition.tradeable and not Trading:IsOffered(slot) then
			local label = Items:GetName(definition) .. (record.amount > 1 and (" x" .. record.amount) or "")
			local button = UI:Button(parent, label, function() offerStack(slot, record) end)

			button:Dock(TOP)
			button:DockMargin(0, 0, 0, UI:Metric("gap"))
		end
	end
end

local function promptMoney()
	UI:Prompt({
		title = L("trading.set_money"),
		label = L("interface.amount"),
		onSubmit = function(text)
			local minor = Currency:Parse(text)
			if not minor or minor < 0 then return end

			Trading:RequestMoney(Currency:ToMajor(minor))
		end,
	})
end

local function addFooterButton(footer, label, onClick, variant)
	local button = UI:Button(footer, label, onClick, variant)

	button:Dock(RIGHT)
	button:SetWide(UI:Scale(BUTTON_WIDTH))
	button:DockMargin(UI:Metric("gap"), 0, 0, 0)

	return button
end

local function buildFooter(frame)
	local footer = UI:Panel(frame, false)

	footer:Dock(BOTTOM)
	footer:SetTall(UI:Scale(FOOTER_HEIGHT))
	footer:DockMargin(0, UI:Metric("gap"), 0, 0)
	addFooterButton(footer, L("trading.cancel"), function() Trading:RequestCancel() end, "danger")
	addFooterButton(footer, L("trading.confirm"), function() Trading:RequestConfirm() end, "success")

	addFooterButton(footer, L("trading.ready"), function()
		local state = Trading:GetState()
		if not state then return end

		Trading:RequestReady(not state.own.ready)
	end, "primary")

	addFooterButton(footer, L("trading.set_money"), promptMoney)
end

local function addColumn(frame, dock)
	local column = UI:Scroll(frame)

	column:Dock(dock)
	column:SetWide(UI:Scale(COLUMN_WIDTH))
	column:DockMargin(0, 0, UI:Metric("gap"), 0)

	return column
end

function panel.Refresh()
	local state = Trading:GetState()
	if not state or not IsValid(panel.frame) then return end

	buildInventory(panel.inventory)
	buildOffer(panel.own, L("trading.your_offer"), state.own, true)
	buildOffer(panel.theirs, L("trading.their_offer"), state.theirs, false)
end

function panel.Open(state)
	if IsValid(panel.frame) then
		panel.frame:Close()
	end

	local name = IsValid(state.partner) and state.partner:Nick() or ""

	panel.frame = UI:Frame(L("trading.title", name), FRAME_WIDTH, FRAME_HEIGHT, "trade")
	panel.frame.OnClose = function()
		if Trading:GetState() then
			Trading:RequestCancel()
		end
	end

	buildFooter(panel.frame)
	panel.inventory = addColumn(panel.frame, LEFT)
	panel.own = addColumn(panel.frame, LEFT)
	panel.theirs = addColumn(panel.frame, FILL)
	panel.Refresh()
end

function panel.Close()
	if not IsValid(panel.frame) then return end

	panel.frame:Close()
end

MODULE:On("TradeOpened", "open-panel", panel.Open)
MODULE:On("TradeStateChanged", "refresh-panel", panel.Refresh)
MODULE:On("TradeEnded", "close-panel", panel.Close)
MODULE:On("InventoryViewChanged", "refresh-trade-items", panel.Refresh)

MODULE:On("TradeRequested", "ask-player", function(requester)
	if not IsValid(requester) then return end

	UI:Confirm({
		title = L("trading.request_title"),
		text = L("trading.request_text", requester:Nick()),
		onConfirm = function() Trading:Answer(requester, true) end,
	})
end)
