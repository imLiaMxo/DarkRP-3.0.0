local MODULE = DarkRP.Modules:Get("economy")
local Economy = DarkRP.Economy

local Database = DarkRP.Database
local Events = DarkRP.Events
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local Util = DarkRP.Util
local LEDGER_TABLE = Economy.LEDGER_TABLE
local ACCOUNTS_TABLE = Economy.ACCOUNTS_TABLE
local KEY_LIFETIME = 900
local KEY_SWEEP_INTERVAL = 120
local DEFAULT_REASON = "other"
local DEFAULT_SOURCE = "unknown"
local EMPTY = {}

Economy.recentKeys = Economy.recentKeys or {}
Economy.stats = Economy.stats or {posted = 0, rejected = 0, volume = 0}

local function actorOf(actor)
	if isstring(actor) then return actor end

	return Util.SteamId64(actor)
end

function Economy:IsTracked(account)
	return self.accounts[account.id] == account
end

function Economy:ExceedsWalletCap(account, balance)
	if account.type ~= "wallet" then return false end

	local cap = Currency:ToMinor(Config:Get("economy.maxWallet"))

	return cap > 0 and balance > cap
end

function Economy:CheckEntry(entry, projected)
	local from, to, amount = entry.from, entry.to, entry.amount

	if not Currency:IsValidAmount(amount) then return "economy.invalid_amount" end
	if not from and not to then return "economy.invalid_account" end
	if from == to then return "economy.same_account" end
	if (from and not self:IsTracked(from)) or (to and not self:IsTracked(to)) then return "economy.invalid_account" end
	if (from and from.frozen) or (to and to.frozen) then return "economy.account_frozen" end

	if from then
		local balance = (projected[from] or from.balance) - amount
		if balance < 0 then return "economy.insufficient_funds" end

		projected[from] = balance
	end

	if not to then return end

	local balance = (projected[to] or to.balance) + amount

	if balance > Currency.MAX_MINOR then return "economy.balance_limit" end
	if self:ExceedsWalletCap(to, balance) then return "economy.wallet_full" end

	projected[to] = balance
end

function Economy:Reject(problem)
	self.stats.rejected = self.stats.rejected + 1

	return false, problem
end

function Economy:Apply(entry)
	local from, to, amount = entry.from, entry.to, entry.amount

	if from then
		from.balance = from.balance - amount
		self:SaveAccount(from)
	end

	if to then
		to.balance = to.balance + amount
		self:SaveAccount(to)
	end

	entry.time = os.time()
	entry.reason = entry.reason or DEFAULT_REASON
	entry.source = entry.source or DEFAULT_SOURCE
	entry.actor = actorOf(entry.actor)

	Database:QueueInsert(LEDGER_TABLE, {
		created_at = entry.time,
		from_account = from and from.id,
		to_account = to and to.id,
		amount = amount,
		reason = entry.reason,
		source = entry.source,
		actor = entry.actor,
		from_balance = from and from.balance,
		to_balance = to and to.balance,
		idem_key = entry.key,
		meta = entry.meta,
	})

	self.stats.posted = self.stats.posted + 1
	self.stats.volume = self.stats.volume + amount
end

function Economy:AnnounceFlow(entry)
	local amount = Currency:ToMajor(entry.amount)
	local receiver = entry.to and self:OwnerPlayer(entry.to)
	local sender = entry.from and self:OwnerPlayer(entry.from)

	if receiver then
		Events:Emit("PlayerEarnedMoney", receiver, amount, entry)
	end

	if sender then
		Events:Emit("PlayerSpentMoney", sender, amount, entry)
	end

	local threshold = Currency:ToMinor(Config:Get("economy.auditThreshold"))

	if threshold <= 0 or entry.amount < threshold then return end

	Events:Emit("Audit", "economy", "large_transaction", {
		actor = entry.actor,
		target = entry.to and Util.FormatId(entry.to.id) or nil,
		data = {amount = entry.amount, reason = entry.reason, source = entry.source, from = entry.from and Util.FormatId(entry.from.id)},
	})
end

function Economy:Announce(entry)
	local from, to = entry.from, entry.to

	if from then
		self:Publish(from)
	end

	if to then
		self:Publish(to)
	end

	local internal = from and to and self:OwnerKey(from) == self:OwnerKey(to)

	if not internal then
		self:AnnounceFlow(entry)
	end

	Events:Emit("TransactionPosted", entry)
end

function Economy:PostMany(entries, key)
	if key and self.recentKeys[key] then return self:Reject("economy.duplicate") end

	local projected = {}

	for i = 1, #entries do
		local problem = self:CheckEntry(entries[i], projected)
		if problem then return self:Reject(problem) end
	end

	for i = 1, #entries do
		local allowed, reason = Events:Query("CanTransact", entries[i])
		if allowed == false then return self:Reject(reason or "economy.blocked") end
	end

	if key then
		self.recentKeys[key] = os.time() + KEY_LIFETIME
		entries[1].key = key
	end

	for i = 1, #entries do
		self:Apply(entries[i])
	end

	for i = 1, #entries do
		self:Announce(entries[i])
	end

	return true, nil, entries
end

function Economy:Post(entry)
	local ok, problem = self:PostMany({entry}, entry.key)
	if not ok then return false, problem end

	return true, nil, entry
end

function Economy:CreditOffline(accountId, amount, options, callback)
	options = options or EMPTY

	if not Currency:IsValidAmount(amount) then
		callback(false)

		return
	end

	local query = "UPDATE " .. ACCOUNTS_TABLE .. " SET balance = balance + ? WHERE id = ? AND frozen = 0"

	Database:Query(query, {amount, accountId}, function(_, _, affected)
		if (affected or 0) < 1 then
			callback(false)

			return
		end

		Database:QueueInsert(LEDGER_TABLE, {
			created_at = os.time(),
			from_account = options.fromId,
			to_account = accountId,
			amount = amount,
			reason = options.reason or DEFAULT_REASON,
			source = options.source or DEFAULT_SOURCE,
			actor = actorOf(options.actor),
			idem_key = options.key,
			meta = options.meta,
		})

		callback(true)
	end, function() callback(false) end)
end

function Economy:HasProcessed(key, callback)
	if self.recentKeys[key] then
		callback(true)

		return
	end

	Database:Count(LEDGER_TABLE, {idem_key = key}, function(total)
		callback(total > 0)
	end, function() callback(false) end)
end

function Economy:Statement(accountId, limit, callback)
	Database:Flush(function()
		Database:Select(LEDGER_TABLE, {
			where = {"from_account = ? OR to_account = ?", accountId, accountId},
			order = "id DESC",
			limit = limit,
		}, callback, function() callback({}) end)
	end)
end

MODULE:Timer("sweep-keys", KEY_SWEEP_INTERVAL, 0, function()
	local now = os.time()

	for key, expires in pairs(Economy.recentKeys) do
		if expires <= now then
			Economy.recentKeys[key] = nil
		end
	end
end)
