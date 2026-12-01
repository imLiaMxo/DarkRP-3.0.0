local MODULE = DarkRP.Modules:Get("business")
local Business = DarkRP.Business

local Database = DarkRP.Database
local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local STAFF_TABLE = Business.STAFF_TABLE
local DEFAULT_ROLE = "employee"

local function saveMember(business, steamId)
	local member = business.staff[steamId]

	Database:QueueUpsert(STAFF_TABLE, {
		business_id = business.id,
		steamid = steamId,
		role = member.role,
		wage = member.wage,
		hired_at = member.hiredAt,
	})
end

function Business:Hire(business, actor, target)
	local steamId = target:SteamID64()

	if not self:IsManager(actor, business) then return false, "business.not_manager" end
	if self:Of(target) then return false, "business.already_staff", target:Nick() end
	if table.Count(business.staff) >= Config:Get("business.maxStaff") then return false, "business.staff_limit" end

	business.staff[steamId] = {role = DEFAULT_ROLE, wage = 0, hiredAt = os.time()}
	business.applications[steamId] = nil
	saveMember(business, steamId)
	self:Publish(steamId)
	Events:Emit("PlayerHired", target, business, actor)
	Events:Emit("Audit", "business", "hired", {actor = actor, target = target, data = {business = business.name}})

	return true
end

function Business:CloseStockFor(business, steamId)
	local inventory = DarkRP.Services:Get("Inventory")
	local stock = inventory and self:Stock(business)
	local ply = PlayerData:GetOnline(steamId)

	if stock and ply then
		inventory:RemoveViewer(ply, stock)
	end
end

function Business:Fire(business, actor, steamId)
	if not business.staff[steamId] then return false, "business.not_staff" end

	local leaving = IsValid(actor) and actor:SteamID64() == steamId

	if not leaving and not self:IsManager(actor, business) then return false, "business.not_manager" end

	business.staff[steamId] = nil
	Database:QueueDelete(STAFF_TABLE, {business_id = business.id, steamid = steamId})
	self:CloseStockFor(business, steamId)
	self:Publish(steamId)
	Events:Emit("PlayerFired", steamId, business, actor)
	Events:Emit("Audit", "business", "fired", {actor = actor, target = steamId, data = {business = business.name}})

	return true
end

function Business:SetWage(business, actor, steamId, wage)
	local member = business.staff[steamId]
	local minor = Currency:ToMinor(wage)
	local limit = Currency:ToMinor(Config:Get("business.maxWage"))

	if not self:IsOwner(actor, business) then return false, "business.not_owner" end
	if not member then return false, "business.not_staff" end
	if not minor or minor < 0 then return false, "economy.invalid_amount" end
	if minor > limit then return false, "business.wage_limit", Currency:Format(limit) end

	member.wage = minor
	saveMember(business, steamId)

	return true
end

function Business:SetRole(business, actor, steamId, role)
	local member = business.staff[steamId]

	if not self:IsOwner(actor, business) then return false, "business.not_owner" end
	if not member then return false, "business.not_staff" end
	if not self.ROLES[role] then return false, "business.role_invalid" end

	member.role = role
	saveMember(business, steamId)

	return true
end

function Business:Apply(ply, business)
	local steamId = ply:SteamID64()

	if self:Of(ply) then return false, "business.already_staff", ply:Nick() end

	business.applications[steamId] = os.time()

	for _, memberId in ipairs(self:Members(business)) do
		local member = PlayerData:GetOnline(memberId)

		if member and self:IsManager(member, business) then
			Commands:Reply(member, "info", "business.application", ply:Nick(), business.name)
		end
	end

	Events:Emit("PlayerAppliedToBusiness", ply, business)

	return true
end

function Business:PayWages(business)
	local account = self:Account(business)
	local unpaid = false

	if not account then return end

	for steamId, member in pairs(business.staff) do
		local ply = PlayerData:GetOnline(steamId)
		local due = ply and PlayerData:IsLoaded(ply) and member.wage > 0

		if due then
			local ok = Economy:TransferMinor(account, Economy:SalaryAccount(ply), member.wage, {
				reason = "wage",
				source = "business_system",
				meta = {business = business.name},
			})

			unpaid = unpaid or not ok
		end
	end

	local owner = PlayerData:GetOnline(business.owner)

	if unpaid and owner then
		Commands:Reply(owner, "warning", "business.wage_unpaid", business.name)
	end
end

function Business:PayAllWages()
	for _, business in pairs(self.list) do
		self:PayWages(business)
	end
end

MODULE:On("PaydayFinished", "pay-wages", function()
	Business:PayAllWages()
end)

Config:Bind("business.wageInterval", "business/wage-interval", function(interval)
	MODULE:RemoveTimer("wages")

	if DarkRP.Modules:IsLoaded("jobs") then return end

	MODULE:Timer("wages", interval, 0, function() Business:PayAllWages() end)
end)
