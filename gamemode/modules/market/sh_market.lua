local MODULE = DarkRP.Modules:Get("market")
local Market = MODULE:Service("Market")

local Net = DarkRP.Net
local Events = DarkRP.Events
local Permissions = DarkRP.Permissions
local Prices = DarkRP.Economy.Prices
local Lang = DarkRP.Lang
local L = DarkRP.L
local PRICE_PREFIX = "market:"
local DEFAULT_CATEGORY = "general"
local DEFAULT_ORDER = 100
local KINDS = {entity = true, shipment = true, item = true, ammo = true, vehicle = true}
local ITEM_KINDS = {shipment = true, item = true}
local BUY_BURST = 4
local BUY_REFILL = 1

Market.entries = Market.entries or {}
Market.KINDS = KINDS

Net:Define("market/buy", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Id},
	burst = BUY_BURST,
	refill = BUY_REFILL,
})

local function byCategoryThenOrder(left, right)
	if left.category ~= right.category then return left.category < right.category end
	if left.sortOrder ~= right.sortOrder then return left.sortOrder < right.sortOrder end

	return left.id < right.id
end

function Market:Register(id, definition)
	if not KINDS[definition.kind] then
		error(string.format("market entry '%s' has unknown kind '%s'", id, tostring(definition.kind)), 2)
	end

	definition.id = id
	definition.category = definition.category or DEFAULT_CATEGORY
	definition.sortOrder = definition.sortOrder or DEFAULT_ORDER
	self.entries[id] = definition
	self.sorted = nil
	Net:Intern(id)
	Prices:Define(PRICE_PREFIX .. id, definition.price or 0, {category = "market"})
	Events:Emit("MarketEntryRegistered", definition)

	return definition
end

function Market:Remove(id)
	self.entries[id] = nil
	self.sorted = nil
end

function Market:Get(id)
	return self.entries[id]
end

function Market:GetAll()
	if self.sorted then return self.sorted end

	local sorted = {}

	for _, entry in pairs(self.entries) do
		sorted[#sorted + 1] = entry
	end

	table.sort(sorted, byCategoryThenOrder)
	self.sorted = sorted

	return sorted
end

function Market:GetPrice(entry, ply)
	return Prices:Get(PRICE_PREFIX .. entry.id, ply, entry) or 0
end

function Market:GetBasePrice(entry)
	return Prices:GetBase(PRICE_PREFIX .. entry.id) or 0
end

function Market:ItemIdOf(entry)
	local items = DarkRP.Services:Get("Items")

	if not items or not DarkRP.Services:Get("Inventory") or not ITEM_KINDS[entry.kind] then return nil end

	local definition = entry.item and items:Get(entry.item) or (entry.weapon and items:ForWeapon(entry.weapon))

	return definition and definition.id or nil
end

function Market:CheapestUnitPrice(itemId)
	local cheapest

	for _, entry in pairs(self.entries) do
		local unit = self:ItemIdOf(entry) == itemId and self:GetBasePrice(entry) / math.max(entry.amount or 1, 1)

		if unit and (not cheapest or unit < cheapest) then
			cheapest = unit
		end
	end

	return cheapest
end

function Market:GetName(entry)
	local name = entry.name or entry.id

	return Lang:Has(name) and L(name) or name
end

local function matchesJob(ply, entry, jobs)
	if not entry.jobs and not entry.flags then return true end

	local job = jobs:Of(ply)

	for _, id in ipairs(entry.jobs or {}) do
		if job and job.id == id then return true end
	end

	for _, flag in ipairs(entry.flags or {}) do
		if jobs:HasFlag(ply, flag) then return true end
	end

	return false
end

function Market:IsAllowed(ply, entry)
	if Permissions:Has(ply, "market.manage") then return true end
	if entry.permission and not Permissions:Has(ply, entry.permission) then return false end

	local jobs = DarkRP.Services:Get("Jobs")

	if jobs and not matchesJob(ply, entry, jobs) then return false end
	if entry.customCheck and entry.customCheck(ply) == false then return false end

	return true
end

function Market:Visible(ply)
	local visible = {}

	for _, entry in ipairs(self:GetAll()) do
		if self:IsAllowed(ply, entry) then
			visible[#visible + 1] = entry
		end
	end

	return visible
end
