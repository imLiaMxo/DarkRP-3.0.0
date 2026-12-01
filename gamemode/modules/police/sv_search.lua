local MODULE = DarkRP.Modules:Get("police")
local Police = DarkRP.Police

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local MAX_AMOUNT = Police.MAX_SEARCH_AMOUNT

Police.fines = Police.fines or {}

local function illegalItems(target)
	local items = DarkRP.Services:Get("Items")
	local inventory = DarkRP.Services:Get("Inventory")
	local found = {}

	if not items or not inventory then return found end

	for _, definition in pairs(items:GetAll()) do
		local amount = definition.illegal and inventory:Count(target, definition.id) or 0

		if amount > 0 then
			found[#found + 1] = {id = definition.id, name = definition.name or definition.id, amount = math.min(amount, MAX_AMOUNT)}
		end
	end

	return found
end

local function weaponNames(target)
	local names = {}

	for _, weapon in ipairs(target:GetWeapons()) do
		names[#names + 1] = weapon:GetClass()
	end

	return names
end

function Police:CanInspect(officer, target)
	if not IsValid(target) or not target:IsPlayer() or target == officer then return false, "core.invalid_target" end
	if not self:IsOfficer(officer) then return false, "police.not_officer" end
	if not self:InRange(officer, target) then return false, "core.too_far" end

	return true
end

function Police:Search(officer, target)
	local ok, problem = self:CanInspect(officer, target)
	if not ok then return false, problem end

	local result = {
		licensed = Vars:Get(target, "license") == true,
		weapons = weaponNames(target),
		items = illegalItems(target),
	}

	Net:Send("police/search", officer, target:EntIndex(), result.licensed, result.weapons, result.items)
	Commands:Reply(target, "warning", "police.search_notice", officer:Nick())
	Events:Emit("PlayerSearched", officer, target, result)

	return true, nil, result
end

function Police:Confiscate(officer, target)
	local ok, problem = self:CanInspect(officer, target)
	if not ok then return false, problem end

	local inventory = DarkRP.Services:Get("Inventory")
	local removed = 0

	for _, entry in ipairs(illegalItems(target)) do
		local taken = inventory:Take(target, entry.id, entry.amount, {reason = "confiscated", actor = officer})

		if taken then
			removed = removed + entry.amount
		end
	end

	Events:Emit("PlayerConfiscated", officer, target, removed)
	Events:Emit("Audit", "police", "confiscated", {actor = officer, target = target, data = {amount = removed}})

	return true, nil, removed
end

function Police:Fine(officer, target, amount, reason)
	local ok, problem = self:CanInspect(officer, target)
	if not ok then return false, problem end

	local minor = Currency:ToMinor(amount)
	local limit = Currency:ToMinor(Config:Get("police.maxFine"))

	if not minor or not Currency:IsValidAmount(minor) then return false, "economy.invalid_amount" end
	if minor > limit then return false, "police.fine_limit", Currency:Format(limit) end
	if self.fines[target] then return false, "police.fine_pending" end

	local cause = string.sub(string.Trim(reason or ""), 1, self.REASON_LENGTH)
	local fine = {officer = officer, amount = minor, reason = cause}

	self.fines[target] = fine

	MODULE:Timer("fine-" .. target:SteamID64(), Config:Get("police.fineTimeout"), 1, function()
		if self.fines[target] ~= fine then return end

		self:ExpireFine(target, fine)
	end)

	Events:Emit("PlayerFined", officer, target, amount, cause)

	return true, nil, fine
end

function Police:ExpireFine(target, fine)
	self.fines[target] = nil

	if IsValid(fine.officer) and IsValid(target) then
		Commands:Reply(fine.officer, "warning", "police.fine_refused", target:Nick())
	end

	Events:Emit("PlayerRefusedFine", target, fine.officer, Currency:ToMajor(fine.amount))
end

function Police:PayFine(target)
	local fine = self.fines[target]
	if not fine then return false, "police.fine_none" end

	local ok, problem = Economy:Post({
		from = Economy:GetWallet(target),
		to = Economy:GetSystemAccount(),
		amount = fine.amount,
		reason = "fine",
		source = "police",
		actor = target,
	})

	if not ok then return false, problem end

	self.fines[target] = nil
	MODULE:RemoveTimer("fine-" .. target:SteamID64())
	Events:Emit("PlayerPaidFine", target, fine.officer, Currency:ToMajor(fine.amount))
	Events:Emit("Audit", "police", "fine_paid", {actor = fine.officer, target = target, data = {amount = fine.amount, reason = fine.reason}})

	return true, nil, fine
end

MODULE:On("PlayerDataUnloading", "forget-fine", function(ply)
	Police.fines[ply] = nil
	MODULE:RemoveTimer("fine-" .. ply:SteamID64())
end)
