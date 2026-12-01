local Inventory = DarkRP.Inventory

local Events = DarkRP.Events
local Config = DarkRP.Config
local Permissions = DarkRP.Permissions

Inventory.restrictions = Inventory.restrictions or {}

local function contains(list, value)
	for i = 1, #list do
		if list[i] == value then return true end
	end

	return false
end

local function hasAnyFlag(jobs, ply, flags)
	for i = 1, #flags do
		if jobs:HasFlag(ply, flags[i]) then return true end
	end

	return false
end

local function reportRestrictionError(err)
	ErrorNoHaltWithStack(err)
end

function Inventory:AddRestriction(id, check)
	self.restrictions[id] = check
end

function Inventory:RemoveRestriction(id)
	self.restrictions[id] = nil
end

function Inventory:CheckHolder(holder, inventory, definition, restrictions)
	local jobs = DarkRP.Services:Get("Jobs")
	local job = jobs and jobs:Of(holder)

	if jobs and restrictions.jobs and not contains(restrictions.jobs, job and job.id) then return false end
	if jobs and restrictions.flags and not hasAnyFlag(jobs, holder, restrictions.flags) then return false end
	if restrictions.permission and not Permissions:Has(holder, restrictions.permission) then return false end
	if restrictions.check and restrictions.check(holder, inventory, definition) == false then return false end

	return true
end

function Inventory:CheckGlobal(holder, inventory, definition)
	for _, check in pairs(self.restrictions) do
		local ok, allowed, reason = xpcall(check, reportRestrictionError, holder, inventory, definition)
		if ok and allowed == false then return false, reason or "inventory.restricted" end
	end

	return true
end

function Inventory:CheckRestrictions(holder, inventory, definition)
	if contains(Config:Get("inventory.blockedItems"), definition.id) then return false, "inventory.restricted" end

	local kind = self.types[inventory.type]
	local restrictions = definition.restrictions

	if kind.accepts and kind.accepts(inventory, definition) == false then return false, "inventory.wrong_inventory" end

	if restrictions and restrictions.inventoryTypes and not contains(restrictions.inventoryTypes, inventory.type) then
		return false, "inventory.wrong_inventory"
	end

	if restrictions and holder and not self:CheckHolder(holder, inventory, definition, restrictions) then
		return false, "inventory.restricted"
	end

	local allowed, reason = self:CheckGlobal(holder, inventory, definition)
	if not allowed then return false, reason end
	if not holder then return true end

	local permitted, problem = Events:Query("CanPlayerHoldItem", holder, definition, inventory)
	if permitted == false then return false, problem or "inventory.restricted" end

	return true
end
