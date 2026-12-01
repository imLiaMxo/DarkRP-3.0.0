local MODULE = DarkRP.Modules:Get("economy")
local Economy = DarkRP.Economy

local UI = DarkRP.UI
local L = DarkRP.L
local Lang = DarkRP.Lang
local Currency = DarkRP.Currency
local FRAME_WIDTH = 900
local FRAME_HEIGHT = 600
local STATEMENT_WIDTH = 640
local STATEMENT_HEIGHT = 520
local ACCOUNT_ROW_HEIGHT = 64
local ACTION_WIDTH = 220
local SECONDS_PER_MINUTE = 60
local DATE_FORMAT = "%d %b %H:%M"
local REASON_PREFIX = "economy.reason."
local REASON_COLUMN = 0.25

local bank = {}

local function promptAmount(title, onAmount)
	UI:Prompt({
		title = title,
		label = L("interface.amount"),
		onSubmit = function(text)
			local minor = Currency:Parse(text)
			if not minor or not Currency:IsValidAmount(minor) then return end

			onAmount(Currency:ToMajor(minor))
		end,
	})
end

local function reasonLabel(reason)
	local phrase = REASON_PREFIX .. reason

	return Lang:Has(phrase) and L(phrase) or reason
end

local function selected()
	return bank.selected and Economy:GetAccount(bank.selected)
end

local function openStatement(accountId, lines)
	local frame = UI:Frame(L("economy.bank_statement"), STATEMENT_WIDTH, STATEMENT_HEIGHT, "receipt")
	local scroll = UI:Scroll(frame)

	scroll:Dock(FILL)

	if #lines == 0 then
		UI:Label(scroll, L("interface.none"), "Body", UI.colors.muted):Dock(TOP)
	end

	for _, line in ipairs(lines) do
		local row = UI:Row(scroll, nil, "surface")
		local color = line.amount >= 0 and UI.colors.money or UI.colors.danger
		local when = os.date(DATE_FORMAT, line.time)

		row.Paint = function(_, width, height)
			local padding = UI:Metric("padding")

			UI:Box(0, 0, width, height, UI.colors.surface)
			UI:Text(when, "Small", padding, height / 2, UI.colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			UI:Text(reasonLabel(line.reason), "Body", width * REASON_COLUMN, height / 2, UI.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			UI:Text(Currency:Format(line.amount), "BodyBold", width - padding, height / 2, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	return accountId
end

local function addAccountRow(parent, account)
	local row = vgui.Create("DButton", parent)
	local kind = Economy:GetAccountType(account.type)

	row:SetText("")
	row:Dock(TOP)
	row:SetTall(UI:Scale(ACCOUNT_ROW_HEIGHT))
	row:DockMargin(0, 0, 0, UI:Metric("gap"))
	row.DoClick = function() bank.selected = account.id end

	row.Paint = function(_, width, height)
		local padding = UI:Metric("padding")
		local active = bank.selected == account.id
		local current = Economy:GetAccount(account.id) or account

		UI:Box(0, 0, width, height, active and UI.colors.hover or UI.colors.surface)
		UI:Text(current.name, "BodyBold", padding, padding)
		UI:Text(L(kind.name) .. "  " .. Economy:AccountNumber(current.id), "Small", padding, height - padding, UI.colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		UI:Text(Currency:Format(current.balance), "Heading", width - padding, height / 2, UI.colors.money, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

local function openAccountDialog()
	local choices = {}

	for id, kind in SortedPairs(Economy.accountTypes) do
		if kind.playerOpenable then
			choices[#choices + 1] = {label = L(kind.name), value = id}
		end
	end

	UI:Choose({
		title = L("economy.bank_open"),
		choices = choices,
		onChoose = function(accountType)
			UI:Prompt({
				title = L("economy.bank_open"),
				label = L("economy.bank_account_name"),
				onSubmit = function(name) Economy:RequestOpen(accountType, name) end,
			})
		end,
	})
end

local function transferDialog(account)
	UI:Prompt({
		title = L("economy.bank_transfer"),
		label = L("economy.bank_recipient"),
		onSubmit = function(number)
			promptAmount(L("economy.bank_transfer"), function(amount)
				Economy:RequestTransfer(account.id, number, nil, amount, "")
			end)
		end,
	})
end

local function orderDialog(account)
	UI:Prompt({
		title = L("economy.bank_new_order"),
		label = L("economy.bank_recipient"),
		onSubmit = function(number)
			promptAmount(L("economy.bank_new_order"), function(amount)
				UI:Prompt({
					title = L("economy.bank_new_order"),
					label = L("economy.bank_interval"),
					numeric = true,
					onSubmit = function(minutes)
						local period = math.floor((tonumber(minutes) or 0) * SECONDS_PER_MINUTE)

						Economy:RequestOrder(account.id, number, amount, period, "")
					end,
				})
			end)
		end,
	})
end

local ACTIONS = {
	{label = "economy.bank_deposit", run = function(account)
		promptAmount(L("economy.bank_deposit"), function(amount) Economy:RequestDeposit(account.id, amount) end)
	end},
	{label = "economy.bank_withdraw", run = function(account)
		promptAmount(L("economy.bank_withdraw"), function(amount) Economy:RequestWithdraw(account.id, amount) end)
	end},
	{label = "economy.bank_transfer", run = transferDialog},
	{label = "economy.bank_statement", run = function(account) Economy:RequestStatement(account.id) end},
	{label = "economy.bank_new_order", run = orderDialog},
	{label = "economy.bank_copy", run = function(account) SetClipboardText(Economy:AccountNumber(account.id)) end},
	{label = "economy.bank_close", variant = "danger", run = function(account)
		UI:Confirm({
			title = L("economy.bank_close"),
			text = account.name,
			danger = true,
			onConfirm = function() Economy:RequestClose(account.id) end,
		})
	end},
}

local function buildActions(parent)
	for _, action in ipairs(ACTIONS) do
		local button = UI:Button(parent, L(action.label), function()
			local account = selected()
			if not account then return end

			action.run(account)
		end, action.variant)

		button:Dock(TOP)
		button:DockMargin(0, 0, 0, UI:Metric("gap"))
	end

	local open = UI:Button(parent, L("economy.bank_open"), openAccountDialog, "primary")

	open:Dock(BOTTOM)
end

local function buildOrders(parent)
	for _, order in ipairs(Economy:GetOrders()) do
		local row = UI:Row(parent, nil, "surface")
		local text = Currency:Format(order.amount) .. "  →  " .. order.to
		local cancel = UI:Button(row, L("economy.bank_cancel_order"), function()
			Economy:RequestOrderCancel(order.id)
		end, "danger")

		cancel:Dock(RIGHT)
		UI:Label(row, text, "Body"):Dock(FILL)
	end
end

function bank.Rebuild()
	if not IsValid(bank.frame) then return end

	bank.list:Clear()

	local accounts = Economy:GetAccounts()

	if not selected() then
		bank.selected = accounts[1] and accounts[1].id
	end

	for _, account in ipairs(accounts) do
		addAccountRow(bank.list, account)
	end

	if #Economy:GetOrders() == 0 then return end

	local heading = UI:Label(bank.list, L("economy.bank_orders"), "Heading", UI.colors.accent)

	heading:Dock(TOP)
	heading:DockMargin(0, UI:Metric("gap"), 0, UI:Metric("gap"))
	buildOrders(bank.list)
end

function Economy:OpenBankMenu()
	if IsValid(bank.frame) then
		bank.frame:Close()
	end

	bank.frame = UI:Frame(L("economy.bank_title"), FRAME_WIDTH, FRAME_HEIGHT, "bank")

	local cash = UI:Label(bank.frame, "", "Body", UI.colors.muted)

	cash:Dock(TOP)
	cash:DockMargin(0, 0, 0, UI:Metric("gap"))
	cash.Think = function(label)
		label:SetText(L("economy.bank_cash", Currency:Format(Economy:GetMoneyMinor(LocalPlayer()))))
	end

	local actions = UI:Panel(bank.frame, false)

	actions:Dock(RIGHT)
	actions:SetWide(UI:Scale(ACTION_WIDTH))
	actions:DockMargin(UI:Metric("padding"), 0, 0, 0)
	buildActions(actions)

	bank.list = UI:Scroll(bank.frame)
	bank.list:Dock(FILL)
	bank.Rebuild()
end

MODULE:On("EconomyBankRequested", "open-bank", function()
	Economy:OpenBankMenu()
end)

MODULE:On("EconomyAccountsChanged", "refresh-bank", bank.Rebuild)
MODULE:On("EconomyOrdersChanged", "refresh-bank-orders", bank.Rebuild)
MODULE:On("EconomyStatementReceived", "show-statement", openStatement)
