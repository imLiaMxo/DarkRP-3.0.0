local MODULE = DarkRP.Modules:Get("economy")
local Economy = DarkRP.Economy

local Database = DarkRP.Database
local Events = DarkRP.Events
local Net = DarkRP.Net
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local Util = DarkRP.Util
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local ACCOUNT_NAME_PATTERN = "^[%w ]+$"
local MIN_NAME_LENGTH = 3
local EMPTY = {}

Economy.atms = Economy.atms or {}

function Economy:RegisterAtm(entity)
	self.atms[entity] = true
end

function Economy:UnregisterAtm(entity)
	self.atms[entity] = nil
end

function Economy:IsNearBank(ply)
	if Config:Get("economy.bankAnywhere") then return true end

	local range = Config:Get("economy.atmRange")
	local origin = ply:GetPos()

	for atm in pairs(self.atms) do
		if IsValid(atm) and origin:DistToSqr(atm:GetPos()) <= range * range then return true end
	end

	return false
end

function Economy:OpenBank(ply)
	self:SyncAccounts(ply)
	self:SyncOrders(ply)
	Net:Send("economy/bank-open", ply)
end

local function fail(ply, problem, ...)
	Commands:Reply(ply, "error", problem or "core.failed", ...)
end

local function bankAccount(ply, id)
	local account = Economy.accounts[id]

	if not account or not Economy:Owns(ply, account) then return nil, "economy.not_owner" end
	if account.type == "wallet" then return nil, "economy.invalid_account" end
	if not Economy:IsNearBank(ply) then return nil, "economy.need_atm" end

	return account
end

local function isTransferable(accountType)
	local definition = Economy.accountTypes[accountType]

	return definition ~= nil and definition.transferable == true
end

function Economy:IsTransferable(accountType)
	return isTransferable(accountType)
end

function Economy:TransferOffline(source, accountId, minor, options, callback)
	options = options or EMPTY

	Database:Flush(function()
		self:TransferStored(source, accountId, minor, options, callback)
	end)
end

function Economy:TransferStored(source, accountId, minor, options, callback)
	Database:First(self.ACCOUNTS_TABLE, {where = {id = accountId}}, function(row)
		if not row or row.frozen or not isTransferable(row.type) then
			callback(false, "economy.invalid_account")

			return
		end

		local loaded = self.accounts[accountId]

		if loaded then
			callback(self:TransferMinor(source, loaded, minor, options))

			return
		end

		local treasury = self:GetSystemAccount()
		local tax = options.tax and treasury and self:TaxOn(options.tax, minor) or 0
		local entries = {self:Entry(source, nil, minor, {
			reason = options.reason,
			source = options.source,
			actor = options.actor,
			meta = {to = Util.FormatId(accountId)},
		})}

		if tax > 0 then
			entries[2] = self:Entry(source, treasury, tax, {reason = options.tax .. "_tax", source = options.source})
		end

		local ok, problem = self:PostMany(entries, options.key)

		if not ok then
			callback(false, problem)

			return
		end

		self:CreditOffline(accountId, minor, {
			reason = options.reason,
			source = options.source,
			actor = options.actor,
			meta = {from = Util.FormatId(source.id)},
		}, function(credited)
			if credited then
				callback(true)

				return
			end

			self:Refund(source, minor)
			callback(false, "core.failed")
		end)
	end, function() callback(false, "core.failed") end)
end

function Economy:Refund(account, minor)
	local refund = {reason = "refund", source = "economy"}

	if self:IsTracked(account) then
		self:Post(self:Entry(nil, account, minor, refund))

		return
	end

	self:CreditOffline(account.id, minor, refund, function(credited)
		if credited then return end

		MODULE:Error("could not refund %d to account %s", minor, Util.FormatId(account.id))
	end)
end

function Economy:ReceivingAccount(ply)
	return self:FindAccount(ply, "checking") or self:GetWallet(ply)
end

MODULE:Receive("economy/deposit", function(ply, accountId, amount)
	local account, problem = bankAccount(ply, accountId)

	if not account then
		fail(ply, problem)

		return
	end

	local ok, failure = Economy:Post({
		from = Economy:GetWallet(ply),
		to = account,
		amount = amount,
		reason = "deposit",
		source = "bank",
		actor = ply,
	})

	if not ok then
		fail(ply, failure)

		return
	end

	Commands:Reply(ply, "success", "economy.deposited", Currency:Format(amount))
end)

MODULE:Receive("economy/withdraw", function(ply, accountId, amount)
	local account, problem = bankAccount(ply, accountId)

	if not account then
		fail(ply, problem)

		return
	end

	local ok, failure = Economy:Post({
		from = account,
		to = Economy:GetWallet(ply),
		amount = amount,
		reason = "withdrawal",
		source = "bank",
		actor = ply,
	})

	if not ok then
		fail(ply, failure)

		return
	end

	Commands:Reply(ply, "success", "economy.withdrew", Currency:Format(amount))
end)

local function finishTransfer(ply, amount, label, recipient)
	return function(ok, failure)
		if not IsValid(ply) then return end

		if not ok then
			fail(ply, failure)

			return
		end

		Commands:Reply(ply, "success", "economy.transferred", Currency:Format(amount), label)

		if IsValid(recipient) then
			Commands:Reply(recipient, "success", "economy.transfer_received", Currency:Format(amount))
		end
	end
end

MODULE:Receive("economy/transfer", function(ply, accountId, number, recipient, amount, note)
	local account, problem = bankAccount(ply, accountId)

	if not account or not isTransferable(account.type) then
		fail(ply, problem or "economy.not_transferable")

		return
	end

	local options = {reason = "transfer", source = "bank", actor = ply, tax = "transfer", meta = {note = note}}

	if recipient then
		if not PlayerData:IsLoaded(recipient) then
			fail(ply, "economy.target_not_ready")

			return
		end

		local destination = Economy:ReceivingAccount(recipient)

		finishTransfer(ply, amount, recipient:Nick(), recipient)(Economy:TransferMinor(account, destination, amount, options))

		return
	end

	local targetId = Economy:ParseAccountNumber(number)

	if not targetId or not Currency:IsValidAmount(amount) then
		fail(ply, targetId and "economy.invalid_amount" or "economy.invalid_account")

		return
	end

	local loaded = Economy.accounts[targetId]

	if loaded and isTransferable(loaded.type) then
		finishTransfer(ply, amount, number, Economy:OwnerPlayer(loaded))(Economy:TransferMinor(account, loaded, amount, options))

		return
	end

	Economy:TransferOffline(account, targetId, amount, options, finishTransfer(ply, amount, number))
end)

MODULE:Receive("economy/open", function(ply, accountType, name)
	local definition = Economy.accountTypes[accountType]
	local cleaned = string.Trim(name)

	if not definition or not definition.playerOpenable then
		fail(ply, "economy.cannot_open")

		return
	end

	if not Economy:IsNearBank(ply) then
		fail(ply, "economy.need_atm")

		return
	end

	if #cleaned < MIN_NAME_LENGTH or not string.match(cleaned, ACCOUNT_NAME_PATTERN) then
		fail(ply, "economy.invalid_name")

		return
	end

	local owned = 0

	for _, account in ipairs(Economy:GetAccounts(ply)) do
		if account.type == accountType then
			owned = owned + 1
		end
	end

	if owned >= (definition.maxPerOwner or 1) then
		fail(ply, "economy.account_limit")

		return
	end

	local ok, failure = Economy:Purchase(ply, Config:Get("economy.openingFee"), {
		untaxed = true,
		reason = "account_opening",
		source = "bank",
		actor = ply,
	})

	if not ok then
		fail(ply, failure)

		return
	end

	local account = Economy:CreateAccount("player", ply:SteamID64(), accountType, cleaned)

	Economy:SyncAccounts(ply)
	Commands:Reply(ply, "success", "economy.account_opened", cleaned, Economy:AccountNumber(account.id))
end)

MODULE:Receive("economy/close", function(ply, accountId)
	local account, problem = bankAccount(ply, accountId)

	if not account then
		fail(ply, problem)

		return
	end

	if account.balance > 0 then
		local ok, failure = Economy:Post({
			from = account,
			to = Economy:GetWallet(ply),
			amount = account.balance,
			reason = "withdrawal",
			source = "bank",
			actor = ply,
		})

		if not ok then
			fail(ply, failure)

			return
		end
	end

	Economy:CancelOrdersFor(account.id)
	Economy:DeleteAccount(account)
	Economy:SyncAccounts(ply)
	Economy:SyncOrders(ply)
	Commands:Reply(ply, "success", "economy.account_closed", account.name)
end)

MODULE:Receive("economy/statement", function(ply, accountId)
	local account = Economy.accounts[accountId]
	if not account or not Economy:Owns(ply, account) then return end

	Economy:Statement(accountId, Economy.MAX_STATEMENT, function(rows)
		if not IsValid(ply) then return end

		local lines = {}

		for i, row in ipairs(rows) do
			local incoming = row.to_account == accountId
			local other = incoming and row.from_account or row.to_account

			lines[i] = {
				time = row.created_at,
				amount = incoming and row.amount or -row.amount,
				balance = (incoming and row.to_balance or row.from_balance) or 0,
				reason = row.reason,
				party = other and Economy:AccountNumber(other) or "",
			}
		end

		Net:Send("economy/statement-data", ply, accountId, lines)
	end)
end)

MODULE:On("AccountClosed", "forget-closed-account", function(account)
	Events:Emit("Audit", "economy", "account_closed", {target = Util.FormatId(account.id), data = {owner = account.ownerId}})
end)

local world = DarkRP.Services:Get("World")

if world then
	world:RegisterPlaceable("darkrp_atm", {name = "economy.atm_label"})
end
