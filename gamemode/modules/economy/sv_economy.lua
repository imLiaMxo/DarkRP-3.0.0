local Economy = DarkRP.Economy

local Events = DarkRP.Events
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local Util = DarkRP.Util
local PlayerData = DarkRP.PlayerData
local Database = DarkRP.Database
local EMPTY = {}

local function isPlayer(value)
	return isentity(value) and IsValid(value) and value:IsPlayer()
end

function Economy:Entry(from, to, amount, options)
	return {
		from = from,
		to = to,
		amount = amount,
		reason = options.reason,
		source = options.source,
		actor = options.actor,
		meta = options.meta,
	}
end

function Economy:ResolveAccount(target, selector)
	if isnumber(target) then return self.accounts[target] end
	if istable(target) then return target end
	if not isPlayer(target) then return nil end
	if selector == nil or selector == "wallet" then return self:GetWallet(target) end
	if isstring(selector) then return self:FindAccount(target, selector) end

	local account = self.accounts[selector]

	return account and self:Owns(target, account) and account or nil
end

function Economy:GetBalanceMinor(target, selector)
	local account = self:ResolveAccount(target, selector)

	return account and account.balance or 0
end

function Economy:GetBalance(target, selector)
	return Currency:ToMajor(self:GetBalanceMinor(target, selector))
end

function Economy:AddMoney(target, amount, options)
	options = options or EMPTY

	local account = self:ResolveAccount(target, options.account)
	local minor = Currency:ToMinor(amount)

	if not account then return false, "economy.invalid_account" end
	if not minor then return false, "economy.invalid_amount" end

	local entry = self:Entry(nil, account, minor, options)

	entry.key = options.key

	return self:Post(entry)
end

function Economy:TakeMoney(target, amount, options)
	options = options or EMPTY

	local account = self:ResolveAccount(target, options.account)
	local minor = Currency:ToMinor(amount)

	if not account then return false, "economy.invalid_account" end
	if not minor then return false, "economy.invalid_amount" end

	local entry = self:Entry(account, nil, minor, options)

	entry.key = options.key

	return self:Post(entry)
end

function Economy:SetMoney(target, amount, options)
	options = options or EMPTY

	local account = self:ResolveAccount(target, options.account)
	local minor = Currency:ToMinor(amount)

	if not account then return false, "economy.invalid_account" end
	if not minor or minor < 0 then return false, "economy.invalid_amount" end

	local difference = minor - account.balance

	if difference == 0 then return true end
	if difference > 0 then return self:Post(self:Entry(nil, account, difference, options)) end

	return self:Post(self:Entry(account, nil, -difference, options))
end

function Economy:TransferMinor(source, destination, minor, options)
	options = options or EMPTY

	if not source or not destination then return false, "economy.invalid_account" end

	local entries = {self:Entry(source, destination, minor, options)}
	local treasury = self:GetSystemAccount()
	local taxable = options.tax and treasury and source ~= treasury and destination ~= treasury
	local tax = taxable and self:TaxOn(options.tax, minor) or 0

	if tax > 0 then
		entries[2] = self:Entry(source, treasury, tax, {
			reason = options.tax .. "_tax",
			source = options.source,
			actor = options.actor,
		})
	end

	local ok, problem = self:PostMany(entries, options.key)
	if not ok then return false, problem end

	return true, nil, entries[1]
end

function Economy:Transfer(from, to, amount, options)
	options = options or EMPTY

	local source = self:ResolveAccount(from, options.fromAccount)
	local destination = self:ResolveAccount(to, options.toAccount)
	local minor = Currency:ToMinor(amount)

	if not minor then return false, "economy.invalid_amount" end

	return self:TransferMinor(source, destination, minor, options)
end

function Economy:Pay(sender, receiver, amount, options)
	options = options or EMPTY

	if sender == receiver then return false, "economy.self_payment" end
	if not sender:Alive() then return false, "core.must_be_alive" end
	if not PlayerData:IsLoaded(receiver) then return false, "economy.target_not_ready" end

	local allowed, reason = Events:Query("CanPlayerPay", sender, receiver, amount)
	if allowed == false then return false, reason or "economy.blocked" end

	local ok, problem, entry = self:Transfer(sender, receiver, amount, {
		reason = "player_payment",
		source = options.source or "economy",
		actor = sender,
		key = options.key,
	})

	if not ok then return false, problem end

	Events:Emit("PlayerPaidPlayer", sender, receiver, amount, entry)

	return true, nil, entry
end

function Economy:Purchase(buyer, price, options)
	options = options or EMPTY

	local account = self:ResolveAccount(buyer, options.account)
	local minor = Currency:ToMinor(price)

	if not account then return false, "economy.invalid_account" end
	if not minor or minor < 0 then return false, "economy.invalid_amount" end

	local treasury = self:GetSystemAccount()
	local seller = options.to and self:ResolveAccount(options.to, options.toAccount)
	local tax = options.untaxed and 0 or self:TaxOn("sales", minor)
	local entries = {}

	if not seller and Config:Get("economy.salesToTreasury") then
		seller = treasury
	end

	if minor > 0 then
		entries[#entries + 1] = self:Entry(account, seller, minor, options)
	end

	if tax > 0 and treasury then
		entries[#entries + 1] = self:Entry(account, treasury, tax, {
			reason = "sales_tax",
			source = options.source,
			actor = options.actor,
		})
	end

	local receipt = {
		price = Currency:ToMajor(minor),
		tax = Currency:ToMajor(tax),
		total = Currency:ToMajor(minor + tax),
	}

	if #entries == 0 then return true, nil, receipt end

	local ok, problem = self:PostMany(entries, options.key)
	if not ok then return false, problem end

	return true, nil, receipt
end

function Economy:PriceWithTax(price)
	local minor = Currency:ToMinor(price) or 0

	return Currency:ToMajor(minor + self:TaxOn("sales", minor))
end

function Economy:SalaryAccount(ply)
	if Config:Get("economy.salaryDestination") == "bank" then
		return self:FindAccount(ply, "checking") or self:GetWallet(ply)
	end

	return self:GetWallet(ply)
end

function Economy:PaySalary(ply, amount, options)
	options = options or EMPTY

	local account = self:SalaryAccount(ply)
	local gross = Currency:ToMinor(amount)

	if not account then return false, "economy.invalid_account" end
	if not gross or gross <= 0 then return false, "economy.invalid_amount" end

	local treasury = self:GetSystemAccount()
	local tax = treasury and self:TaxOn("income", gross) or 0
	local net = gross - tax
	local funded = Config:Get("economy.salariesFromTreasury") and treasury and treasury.balance >= net
	local entries = {}

	if net > 0 then
		entries[#entries + 1] = self:Entry(funded and treasury or nil, account, net, {
			reason = options.reason or "salary",
			source = options.source or "economy",
			meta = options.meta,
		})
	end

	if tax > 0 and not funded then
		entries[#entries + 1] = self:Entry(nil, treasury, tax, {reason = "income_tax", source = "economy"})
	end

	if #entries == 0 then return false, "economy.invalid_amount" end

	local ok, problem = self:PostMany(entries, options.key)
	if not ok then return false, problem end

	Events:Emit("PlayerReceivedSalary", ply, Currency:ToMajor(net), Currency:ToMajor(tax))

	return true, nil, {net = Currency:ToMajor(net), tax = Currency:ToMajor(tax)}
end

function Economy:SetFrozen(account, frozen, actor)
	account.frozen = frozen
	self:SaveAccount(account)
	Events:Emit("Audit", "economy", frozen and "account_frozen" or "account_unfrozen", {
		actor = actor,
		target = Util.FormatId(account.id),
	})

	local owner = self:OwnerPlayer(account)

	if owner then
		self:SyncAccounts(owner)
	end
end

function Economy:SetTaxRate(id, percent, actor)
	local definition = self.taxes[id]
	if not definition then return false, "economy.tax_unknown" end

	local limit = Config:Get("economy.mayorTaxLimit")
	local permissions = DarkRP.Permissions
	local unrestricted = not IsValid(actor) or permissions:Has(actor, "economy.manage")

	if not unrestricted and percent > limit then return false, "economy.tax_limit", limit end

	local ok = Config:Set(definition.config, percent, {source = "runtime", persist = true, actor = actor})
	if not ok then return false, "economy.invalid_amount" end

	Events:Emit("TaxRateChanged", id, percent, actor)

	return true
end

function Economy.Prices:Set(key, price)
	local overrides = table.Copy(Config:Get("economy.prices"))

	overrides[key] = price

	return Config:Set("economy.prices", overrides, {source = "runtime", persist = true})
end

function Economy:Inspect(steamId, callback)
	local function withAccounts(accounts)
		local ids, marks = {}, {}

		for i, account in ipairs(accounts) do
			ids[i] = account.id
			marks[i] = "?"
		end

		if #ids == 0 then
			callback({accounts = accounts, recent = {}})

			return
		end

		local list = table.concat(marks, ", ")
		local where = {"from_account IN (" .. list .. ") OR to_account IN (" .. list .. ")"}

		for _ = 1, 2 do
			table.Add(where, ids)
		end

		Database:Flush(function()
			Database:Select(self.LEDGER_TABLE, {where = where, order = "id DESC", limit = self.MAX_STATEMENT}, function(recent)
				callback({accounts = accounts, recent = recent})
			end, function() callback({accounts = accounts, recent = {}}) end)
		end)
	end

	if self:IsOwnerLoaded("player", steamId) then
		withAccounts(self:GetAccountsOf("player", steamId))

		return
	end

	Database:Select(self.ACCOUNTS_TABLE, {where = {owner_type = "player", owner_id = steamId}}, function(rows)
		local accounts = {}

		for i, row in ipairs(rows) do
			accounts[i] = {id = row.id, type = row.type, name = row.name, balance = row.balance, frozen = row.frozen}
		end

		withAccounts(accounts)
	end, function() callback({accounts = {}, recent = {}}) end)
end
