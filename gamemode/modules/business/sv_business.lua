local MODULE = DarkRP.Modules:Get("business")
local Business = DarkRP.Business

local Database = DarkRP.Database
local Events = DarkRP.Events
local Config = DarkRP.Config
local Vars = DarkRP.Vars
local Economy = DarkRP.Economy
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local BUSINESS_TABLE = "darkrp_businesses"
local STAFF_TABLE = "darkrp_business_staff"
local NAME_PATTERN = "^[%w%s'&%.%-]+$"
local MIN_NAME_LENGTH = 3

Business.list = Business.list or {}
Business.loading = Business.loading or {}
Business.STAFF_TABLE = STAFF_TABLE

MODULE:Table(BUSINESS_TABLE, {
	columns = {
		{"id", "bigint"},
		{"name", "string", length = 48},
		{"owner", "steamid"},
		{"description", "string", length = 160},
		{"prices", "json"},
		{"created_at", "time"},
	},
	primary = {"id"},
	indexes = {{"owner"}, {"name"}},
})

MODULE:Table(STAFF_TABLE, {
	columns = {
		{"business_id", "bigint"},
		{"steamid", "steamid"},
		{"role", "string", length = 16},
		{"wage", "bigint"},
		{"hired_at", "time"},
	},
	primary = {"business_id", "steamid"},
	indexes = {{"steamid"}},
})

function Business:OwnerKey(business)
	return Util.FormatId(business.id)
end

function Business:Save(business)
	Database:QueueUpsert(BUSINESS_TABLE, {
		id = business.id,
		name = business.name,
		owner = business.owner,
		description = business.description,
		prices = business.prices,
		created_at = business.createdAt,
	})
end

function Business:Get(id)
	return self.list[id]
end

function Business:OwnedBy(steamId)
	for _, business in pairs(self.list) do
		if business.owner == steamId then return business end
	end
end

function Business:Of(ply)
	local steamId = ply:SteamID64()

	for _, business in pairs(self.list) do
		if business.owner == steamId or business.staff[steamId] then return business end
	end
end

function Business:IsOwner(ply, business)
	return business.owner == ply:SteamID64()
end

function Business:IsManager(ply, business)
	local member = business.staff[ply:SteamID64()]

	return self:IsOwner(ply, business) or (member ~= nil and member.role == "manager")
end

function Business:IsStaff(ply, business)
	return self:IsOwner(ply, business) or business.staff[ply:SteamID64()] ~= nil
end

function Business:Account(business)
	return Economy:FindAccountOf("business", self:OwnerKey(business), "business")
end

function Business:Stock(business)
	local inventory = DarkRP.Services:Get("Inventory")
	if not inventory then return nil end

	return inventory:GetOwned("business", self:OwnerKey(business), "shop")
end

function Business:Publish(steamId)
	local ply = PlayerData:GetOnline(steamId)
	if not ply then return end

	local business = self:Of(ply)

	Vars:Set(ply, "business", business and business.name or nil)
end

function Business:Members(business)
	local members = {business.owner}

	for steamId in pairs(business.staff) do
		members[#members + 1] = steamId
	end

	return members
end

local function loadRelated(business, done)
	local key = Business:OwnerKey(business)
	local inventory = DarkRP.Services:Get("Inventory")

	Util.Parallel({
		function(finish) Economy:LoadOwner("business", key, finish) end,
		function(finish)
			if not inventory then
				finish()

				return
			end

			inventory:LoadOwner("business", key, finish)
		end,
		function(finish)
			Database:Select(STAFF_TABLE, {where = {business_id = business.id}}, function(rows)
				for _, row in ipairs(rows) do
					business.staff[row.steamid] = {role = row.role, wage = row.wage, hiredAt = row.hired_at}
				end

				finish()
			end, finish)
		end,
	}, done)
end

function Business:Load(id, callback)
	if self.list[id] then
		callback(self.list[id])

		return
	end

	if self.loading[id] then
		table.insert(self.loading[id], callback)

		return
	end

	self.loading[id] = {callback}

	local function settle(business)
		local waiting = self.loading[id]

		self.loading[id] = nil

		for _, waiter in ipairs(waiting) do
			waiter(business)
		end
	end

	Database:First(BUSINESS_TABLE, {where = {id = id}}, function(row)
		if not row then
			settle(nil)

			return
		end

		local business = {
			id = row.id,
			name = row.name,
			owner = row.owner,
			description = row.description or "",
			prices = row.prices or {},
			createdAt = row.created_at,
			staff = {},
			applications = {},
		}

		loadRelated(business, function()
			self.list[id] = business
			Events:Emit("BusinessLoaded", business)
			settle(business)
		end)
	end, function() settle(nil) end)
end

function Business:ValidateName(name)
	local valid = #name >= MIN_NAME_LENGTH and #name <= self.NAME_LENGTH and string.match(name, NAME_PATTERN)

	return valid ~= nil and valid ~= false
end

function Business:Register(ply, name)
	local steamId = ply:SteamID64()

	local business = {
		id = Database:NextId(),
		name = name,
		owner = steamId,
		description = "",
		prices = {},
		createdAt = os.time(),
		staff = {},
		applications = {},
	}

	self.list[business.id] = business
	self:Save(business)
	Economy:CreateAccount("business", self:OwnerKey(business), "business", name)

	local inventory = DarkRP.Services:Get("Inventory")

	if inventory then
		inventory:Create("shop", "business", self:OwnerKey(business))
	end

	self:Publish(steamId)
	Events:Emit("BusinessCreated", business, ply)
	Events:Emit("Audit", "business", "created", {actor = ply, target = name})

	return business
end

function Business:Create(ply, name, callback)
	local cleaned = string.Trim(name)

	if self:OwnedBy(ply:SteamID64()) then
		callback(false, "business.already_owner")

		return
	end

	if not self:ValidateName(cleaned) then
		callback(false, "business.name_invalid")

		return
	end

	Database:First(BUSINESS_TABLE, {where = {name = cleaned}}, function(existing)
		if not IsValid(ply) then return end

		local taken = existing ~= nil or self:NameInUse(cleaned)

		if taken or self:OwnedBy(ply:SteamID64()) then
			callback(false, taken and "business.name_taken" or "business.already_owner")

			return
		end

		local paid, problem = Economy:Purchase(ply, Config:Get("business.registrationFee"), {
			untaxed = true,
			reason = "business_registration",
			source = "business_system",
			actor = ply,
		})

		if not paid then
			callback(false, problem)

			return
		end

		callback(true, nil, self:Register(ply, cleaned))
	end, function() callback(false, "core.failed") end)
end

function Business:NameInUse(name)
	local wanted = string.lower(name)

	for _, business in pairs(self.list) do
		if string.lower(business.name) == wanted then return true end
	end

	return false
end

function Business:PayOut(business, actor)
	local account = self:Account(business)
	if not account or account.balance <= 0 then return true end

	local owner = PlayerData:GetOnline(business.owner)
	local wallet = owner and Economy:GetWallet(owner)

	if not wallet then return false, "business.owner_absent" end

	return Economy:Post({
		from = account,
		to = wallet,
		amount = account.balance,
		reason = "business_closed",
		source = "business_system",
		actor = actor,
	})
end

function Business:Close(business, actor)
	local stock = self:Stock(business)
	local inventory = DarkRP.Services:Get("Inventory")
	local occupied = stock and #inventory:ItemList(stock) > 0

	if occupied or self:CountShops(business) > 0 then return false, "business.stock_not_empty" end

	local paid, problem = self:PayOut(business, actor)
	if not paid then return false, problem end

	local account = self:Account(business)

	if account then
		Economy:DeleteAccount(account)
	end

	if stock then
		inventory:Delete(stock)
	end

	local members = self:Members(business)

	self.list[business.id] = nil
	Database:QueueDelete(BUSINESS_TABLE, {id = business.id})
	Database:QueueDelete(STAFF_TABLE, {business_id = business.id})

	for _, steamId in ipairs(members) do
		self:Publish(steamId)
	end

	Events:Emit("BusinessClosed", business, actor)
	Events:Emit("Audit", "business", "closed", {actor = actor, target = business.name})

	return true
end

function Business:Deposit(ply, business, amount)
	return Economy:Transfer(ply, self:Account(business), amount, {
		reason = "business_deposit",
		source = "business_system",
		actor = ply,
	})
end

function Business:Withdraw(ply, business, amount)
	if not self:IsOwner(ply, business) then return false, "business.not_owner" end

	return Economy:Transfer(self:Account(business), ply, amount, {
		reason = "business_withdrawal",
		source = "business_system",
		actor = ply,
	})
end

local function relatedIds(steamId, callback)
	local ids = {}

	Util.Parallel({
		function(finish)
			Database:Select(BUSINESS_TABLE, {where = {owner = steamId}, columns = {"id"}}, function(rows)
				for _, row in ipairs(rows) do
					ids[row.id] = true
				end

				finish()
			end, finish)
		end,
		function(finish)
			Database:Select(STAFF_TABLE, {where = {steamid = steamId}, columns = {"business_id"}}, function(rows)
				for _, row in ipairs(rows) do
					ids[row.business_id] = true
				end

				finish()
			end, finish)
		end,
	}, function() callback(ids) end)
end

PlayerData:RegisterLoader("business", function(ply, steamId, done)
	relatedIds(steamId, function(ids)
		local tasks = {}

		for id in pairs(ids) do
			tasks[#tasks + 1] = function(finish) Business:Load(id, finish) end
		end

		Util.Parallel(tasks, function()
			if IsValid(ply) then
				Business:Publish(steamId)
			end

			done(true)
		end)
	end)
end)
