local MODULE = DarkRP.Modules:Get("economy")
local Economy = DarkRP.Economy

local Net = DarkRP.Net
local Events = DarkRP.Events
local Currency = DarkRP.Currency

Economy.accounts = Economy.accounts or {}
Economy.orders = Economy.orders or {}

function Economy:GetAccounts()
	return self.accounts
end

function Economy:GetAccount(id)
	for _, account in ipairs(self.accounts) do
		if account.id == id then return account end
	end
end

function Economy:GetOrders()
	return self.orders
end

function Economy:RequestDeposit(accountId, amount)
	return Net:SendToServer("economy/deposit", accountId, Currency:ToMinor(amount) or 0)
end

function Economy:RequestWithdraw(accountId, amount)
	return Net:SendToServer("economy/withdraw", accountId, Currency:ToMinor(amount) or 0)
end

function Economy:RequestTransfer(accountId, number, recipient, amount, note)
	return Net:SendToServer("economy/transfer", accountId, number or "", recipient, Currency:ToMinor(amount) or 0, note or "")
end

function Economy:RequestOpen(accountType, name)
	return Net:SendToServer("economy/open", accountType, name)
end

function Economy:RequestClose(accountId)
	return Net:SendToServer("economy/close", accountId)
end

function Economy:RequestStatement(accountId)
	return Net:SendToServer("economy/statement", accountId)
end

function Economy:RequestOrder(accountId, number, amount, period, reason)
	return Net:SendToServer("economy/order-create", accountId, number, Currency:ToMinor(amount) or 0, period, reason or "")
end

function Economy:RequestOrderCancel(orderId)
	return Net:SendToServer("economy/order-cancel", orderId)
end

MODULE:Receive("economy/accounts", function(accounts)
	Economy.accounts = accounts
	Events:Emit("EconomyAccountsChanged")
end)

MODULE:Receive("economy/balance", function(id, balance)
	local account = Economy:GetAccount(id)
	if not account then return end

	account.balance = balance
	Events:Emit("EconomyAccountsChanged")
end)

MODULE:Receive("economy/orders", function(orders)
	Economy.orders = orders
	Events:Emit("EconomyOrdersChanged")
end)

MODULE:Receive("economy/statement-data", function(accountId, lines)
	Events:Emit("EconomyStatementReceived", accountId, lines)
end)

MODULE:Receive("economy/bank-open", function()
	Events:Emit("EconomyBankRequested")
end)
