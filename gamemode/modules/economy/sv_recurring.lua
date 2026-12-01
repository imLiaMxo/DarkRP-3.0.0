local MODULE = DarkRP.Modules:Get("economy")
local Economy = DarkRP.Economy

local Database = DarkRP.Database
local Net = DarkRP.Net
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local ORDERS_TABLE = Economy.ORDERS_TABLE
local ORDER_CHECK_INTERVAL = 60
local PERCENT = 100
local MAX_PERIOD = 2 ^ 31 - 1

Economy.orders = Economy.orders or {}

local function fromRow(row)
	return {
		id = row.id,
		fromAccount = row.from_account,
		toAccount = row.to_account,
		amount = row.amount,
		period = row.period,
		nextRun = row.next_run,
		reason = row.reason,
		createdBy = row.created_by,
		failures = row.failures,
		active = row.active,
	}
end

function Economy:SaveOrder(order)
	Database:QueueUpsert(ORDERS_TABLE, {
		id = order.id,
		from_account = order.fromAccount,
		to_account = order.toAccount,
		amount = order.amount,
		period = order.period,
		next_run = order.nextRun,
		reason = order.reason,
		created_by = order.createdBy,
		failures = order.failures,
		active = order.active,
	})
end

function Economy:LoadOrders(steamId, done)
	Database:Select(ORDERS_TABLE, {where = {created_by = steamId, active = true}}, function(rows)
		for _, row in ipairs(rows) do
			self.orders[row.id] = self.orders[row.id] or fromRow(row)
		end

		done()
	end, function() done() end)
end

function Economy:UnloadOrders(steamId)
	for id, order in pairs(self.orders) do
		if order.createdBy == steamId then
			self.orders[id] = nil
		end
	end
end

function Economy:OrdersOf(steamId)
	local list = {}

	for _, order in pairs(self.orders) do
		if order.createdBy == steamId and order.active then
			list[#list + 1] = order
		end
	end

	table.sort(list, function(left, right) return left.id < right.id end)

	return list
end

function Economy:SyncOrders(ply)
	if not PlayerData:IsReady(ply) then return end

	local records = {}

	for i, order in ipairs(self:OrdersOf(ply:SteamID64())) do
		records[i] = {
			id = order.id,
			from = order.fromAccount,
			to = self:AccountNumber(order.toAccount),
			amount = order.amount,
			period = order.period,
			nextRun = order.nextRun,
			reason = order.reason,
		}
	end

	Net:Send("economy/orders", ply, records)
end

function Economy:CancelOrder(order)
	order.active = false
	self:SaveOrder(order)
	self.orders[order.id] = nil
end

function Economy:CancelOrdersFor(accountId)
	for _, order in pairs(self.orders) do
		if order.fromAccount == accountId then
			self:CancelOrder(order)
		end
	end
end

function Economy:CreateOrder(ply, source, targetId, amount, period, reason)
	local steamId = ply:SteamID64()

	if #self:OrdersOf(steamId) >= Config:Get("economy.maxStandingOrders") then return false, "economy.order_limit" end
	if not Currency:IsValidAmount(amount) then return false, "economy.invalid_amount" end
	if source.id == targetId then return false, "economy.same_account" end

	local minimum = Config:Get("economy.minimumOrderInterval")

	if period < minimum or period > MAX_PERIOD then
		return false, "economy.order_interval", Util.FormatDuration(minimum)
	end

	local order = {
		id = Database:NextId(),
		fromAccount = source.id,
		toAccount = targetId,
		amount = amount,
		period = period,
		nextRun = os.time() + period,
		reason = reason ~= "" and reason or "standing_order",
		createdBy = steamId,
		failures = 0,
		active = true,
	}

	self.orders[order.id] = order
	self:SaveOrder(order)

	return true, nil, order
end

function Economy:SettleOrder(order, ok)
	local owner = PlayerData:GetOnline(order.createdBy)

	order.nextRun = os.time() + order.period
	order.failures = ok and 0 or order.failures + 1

	if not ok and owner then
		Commands:Reply(owner, "warning", "economy.order_failed", Currency:Format(order.amount))
	end

	if order.failures >= Config:Get("economy.orderFailureLimit") then
		self:CancelOrder(order)
	else
		self:SaveOrder(order)
	end

	if owner then
		self:SyncOrders(owner)
	end
end

function Economy:RunOrder(order)
	local source = self.accounts[order.fromAccount]
	if not source then return end

	local options = {
		reason = "standing_order",
		source = "bank",
		actor = order.createdBy,
		tax = "transfer",
		meta = {order = Util.FormatId(order.id)},
	}

	local destination = self.accounts[order.toAccount]

	if destination then
		local payable = self:IsTransferable(destination.type)

		self:SettleOrder(order, payable and (self:TransferMinor(source, destination, order.amount, options)) or false)

		return
	end

	order.nextRun = os.time() + order.period

	self:TransferOffline(source, order.toAccount, order.amount, options, function(ok)
		self:SettleOrder(order, ok)
	end)
end

function Economy:RunOrders()
	local now = os.time()

	for _, order in pairs(self.orders) do
		if order.active and order.nextRun <= now then
			self:RunOrder(order)
		end
	end
end

function Economy:PayInterest()
	local rate = Config:Get("economy.interestRate")
	local cap = Currency:ToMinor(Config:Get("economy.interestCap"))

	if rate <= 0 then return end

	for _, account in pairs(self.accounts) do
		local definition = self.accountTypes[account.type]
		local interest = definition and definition.interest and math.floor(account.balance * rate / PERCENT) or 0

		if cap > 0 then
			interest = math.min(interest, cap)
		end

		if interest > 0 and not account.frozen then
			self:Post({to = account, amount = interest, reason = "interest", source = "bank"})
		end
	end
end

local function ownedBankAccount(ply, id)
	local account = Economy.accounts[id]

	if not account or not Economy:Owns(ply, account) or account.type == "wallet" then return nil end

	return account
end

MODULE:Receive("economy/order-create", function(ply, accountId, number, amount, period, reason)
	local source = ownedBankAccount(ply, accountId)
	local targetId = Economy:ParseAccountNumber(number)

	if not source or not targetId or not Economy:IsNearBank(ply) then
		Commands:Reply(ply, "error", Economy:IsNearBank(ply) and "economy.invalid_account" or "economy.need_atm")

		return
	end

	Database:First(Economy.ACCOUNTS_TABLE, {where = {id = targetId}}, function(row)
		if not IsValid(ply) then return end

		local target = Economy.accounts[targetId] or row

		if not target or not Economy:IsTransferable(target.type) then
			Commands:Reply(ply, "error", "economy.invalid_account")

			return
		end

		local ok, problem, detail = Economy:CreateOrder(ply, source, targetId, amount, period, reason)

		if not ok then
			Commands:Reply(ply, "error", problem, detail)

			return
		end

		Economy:SyncOrders(ply)
		Commands:Reply(ply, "success", "economy.order_created", Currency:Format(amount), Util.FormatDuration(period))
	end, function() Commands:Reply(ply, "error", "core.failed") end)
end)

MODULE:Receive("economy/order-cancel", function(ply, orderId)
	local order = Economy.orders[orderId]
	if not order or order.createdBy ~= ply:SteamID64() then return end

	Economy:CancelOrder(order)
	Economy:SyncOrders(ply)
	Commands:Reply(ply, "success", "economy.order_cancelled")
end)

MODULE:Timer("standing-orders", ORDER_CHECK_INTERVAL, 0, function()
	Economy:RunOrders()
end)

Config:Bind("economy.interestInterval", "economy/interest-interval", function(interval)
	MODULE:Timer("interest", interval, 0, function() Economy:PayInterest() end)
end)
