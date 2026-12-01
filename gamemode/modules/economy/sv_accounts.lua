local MODULE = DarkRP.Modules:Get("economy")
local Economy = DarkRP.Economy

local Database = DarkRP.Database
local Events = DarkRP.Events
local Net = DarkRP.Net
local Vars = DarkRP.Vars
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local PlayerData = DarkRP.PlayerData
local ACCOUNTS_TABLE = Economy.ACCOUNTS_TABLE
local SYSTEM_OWNER = "server"
local TREASURY = "treasury"
local EMPTY = {}

Economy.accounts = Economy.accounts or {}
Economy.owners = Economy.owners or {}
Economy.SYSTEM_OWNER = SYSTEM_OWNER

local function ownerKey(ownerType, ownerId)
	return ownerType .. ":" .. ownerId
end

local function fromRow(row)
	return {
		id = row.id,
		ownerType = row.owner_type,
		ownerId = row.owner_id,
		type = row.type,
		name = row.name,
		balance = row.balance,
		frozen = row.frozen,
		createdAt = row.created_at,
	}
end

function Economy:OwnerKey(account)
	return ownerKey(account.ownerType, account.ownerId)
end

function Economy:Track(account)
	local key = self:OwnerKey(account)

	self.accounts[account.id] = account
	self.owners[key] = self.owners[key] or {}
	self.owners[key][account.id] = account
end

function Economy:Untrack(account)
	local owned = self.owners[self:OwnerKey(account)]

	self.accounts[account.id] = nil

	if owned then
		owned[account.id] = nil
	end
end

function Economy:SaveAccount(account)
	Database:QueueUpsert(ACCOUNTS_TABLE, {
		id = account.id,
		owner_type = account.ownerType,
		owner_id = account.ownerId,
		type = account.type,
		name = account.name,
		balance = account.balance,
		frozen = account.frozen,
		created_at = account.createdAt,
	})
end

function Economy:CreateAccount(ownerType, ownerId, accountType, name)
	local account = {
		id = Database:NextId(),
		ownerType = ownerType,
		ownerId = ownerId,
		type = accountType,
		name = name or accountType,
		balance = 0,
		frozen = false,
		createdAt = os.time(),
	}

	self:Track(account)
	self:SaveAccount(account)
	Events:Emit("AccountOpened", account)

	return account
end

function Economy:DeleteAccount(account)
	self:Untrack(account)
	Database:QueueDelete(ACCOUNTS_TABLE, {id = account.id})
	Events:Emit("AccountClosed", account)
end

function Economy:GetAccount(id)
	return self.accounts[id]
end

function Economy:GetAccountsOf(ownerType, ownerId)
	local list = {}

	for _, account in pairs(self.owners[ownerKey(ownerType, ownerId)] or EMPTY) do
		list[#list + 1] = account
	end

	table.sort(list, function(left, right) return left.id < right.id end)

	return list
end

function Economy:GetAccounts(ply)
	return self:GetAccountsOf("player", ply:SteamID64())
end

function Economy:FindAccountOf(ownerType, ownerId, accountType)
	for _, account in ipairs(self:GetAccountsOf(ownerType, ownerId)) do
		if account.type == accountType then return account end
	end
end

function Economy:FindAccount(ply, accountType)
	return self:FindAccountOf("player", ply:SteamID64(), accountType)
end

function Economy:GetWallet(ply)
	return self:FindAccount(ply, "wallet")
end

function Economy:GetSystemAccount(name)
	return self:FindAccountOf("system", SYSTEM_OWNER, name or TREASURY)
end

function Economy:Owns(ply, account)
	return account.ownerType == "player" and account.ownerId == ply:SteamID64()
end

function Economy:OwnerPlayer(account)
	if account.ownerType ~= "player" then return nil end

	local ply = PlayerData:GetOnline(account.ownerId)
	if not ply or not PlayerData:IsLoaded(ply) then return nil end

	return ply
end

function Economy:IsOwnerLoaded(ownerType, ownerId)
	return self.owners[ownerKey(ownerType, ownerId)] ~= nil
end

function Economy:LoadOwner(ownerType, ownerId, callback)
	Database:Select(ACCOUNTS_TABLE, {where = {owner_type = ownerType, owner_id = ownerId}}, function(rows)
		local key = ownerKey(ownerType, ownerId)

		self.owners[key] = self.owners[key] or {}

		for _, row in ipairs(rows) do
			if not self.accounts[row.id] then
				self:Track(fromRow(row))
			end
		end

		callback(self:GetAccountsOf(ownerType, ownerId))
	end, function() callback(nil) end)
end

function Economy:UnloadOwner(ownerType, ownerId)
	local key = ownerKey(ownerType, ownerId)

	for id in pairs(self.owners[key] or EMPTY) do
		self.accounts[id] = nil
	end

	self.owners[key] = nil
end

function Economy:AccountList(ply)
	local list = {}

	for _, account in ipairs(self:GetAccounts(ply)) do
		if account.type ~= "wallet" then
			list[#list + 1] = account
		end
	end

	return list
end

function Economy:SyncAccounts(ply)
	if not PlayerData:IsReady(ply) then return end

	Net:Send("economy/accounts", ply, self:AccountList(ply))
end

function Economy:Publish(account)
	Events:Emit("AccountBalanceChanged", account)

	local ply = self:OwnerPlayer(account)
	if not ply then return end

	if account.type == "wallet" then
		Vars:Set(ply, "money", account.balance)

		return
	end

	if PlayerData:IsReady(ply) then
		Net:Send("economy/balance", ply, account.id, account.balance)
	end
end

function Economy:EnsureDefaults(ply, steamId)
	local wallet = self:FindAccountOf("player", steamId, "wallet")

	if not wallet then
		wallet = self:CreateAccount("player", steamId, "wallet", "Wallet")

		local starting = Currency:ToMinor(Config:Get("economy.startingMoney"))

		if starting > 0 then
			self:Post({to = wallet, amount = starting, reason = "starting_balance", source = "economy", actor = steamId})
		end
	end

	local needsChecking = Config:Get("economy.autoOpenChecking") and not self:FindAccountOf("player", steamId, "checking")

	if needsChecking then
		self:CreateAccount("player", steamId, "checking", "Current Account")
	end

	Vars:Set(ply, "money", wallet.balance)
end

PlayerData:RegisterLoader("economy", function(ply, steamId, done)
	Economy:LoadOwner("player", steamId, function(accounts)
		if not accounts or not IsValid(ply) then
			done(false)

			return
		end

		Economy:EnsureDefaults(ply, steamId)
		Economy:LoadOrders(steamId, function() done(true) end)
	end)
end)

MODULE:On("PlayerReady", "sync-accounts", function(ply)
	Economy:SyncAccounts(ply)
	Economy:SyncOrders(ply)
end)

MODULE:On("PlayerDataUnloaded", "unload-accounts", function(steamId)
	if PlayerData:HasSession(steamId) then return end

	Economy:UnloadOrders(steamId)
	Economy:UnloadOwner("player", steamId)
end)

local function loadSystemAccounts()
	Economy:LoadOwner("system", SYSTEM_OWNER, function(accounts)
		if not accounts then return end

		if not Economy:GetSystemAccount(TREASURY) then
			Economy:CreateAccount("system", SYSTEM_OWNER, TREASURY, "Treasury")
		end

		Events:Emit("EconomyReady")
	end)
end

MODULE:On("DatabaseReady", "load-system-accounts", loadSystemAccounts)

if Database:IsReady() then
	loadSystemAccounts()
end
