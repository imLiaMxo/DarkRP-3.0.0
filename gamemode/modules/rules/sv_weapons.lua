local MODULE = DarkRP.Modules:Get("rules")
local Rules = DarkRP.Rules

local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Services = DarkRP.Services
local WILDCARD = "*"
local EMPTY = {}

local undroppable = {exact = {}, prefixes = {}}

local function contains(list, class)
	for _, entry in ipairs(list or EMPTY) do
		if entry == class then return true end
	end

	return false
end

function Rules:IsUndroppable(class)
	if undroppable.exact[class] then return true end

	for _, prefix in ipairs(undroppable.prefixes) do
		if string.sub(class, 1, #prefix) == prefix then return true end
	end

	return false
end

function Rules:IsLoadoutWeapon(ply, class)
	local jobs = Services:Get("Jobs")
	if not jobs then return false end

	local job = jobs:Of(ply)

	return contains(Config:Get("jobs.defaultWeapons"), class) or contains(job and job.weapons, class)
end

function Rules:CanDropWeapon(ply, weapon)
	if not IsValid(weapon) then return false, "rules.no_weapon" end

	local class = weapon:GetClass()

	if self:IsUndroppable(class) then return false, "rules.cannot_drop" end
	if self:IsLoadoutWeapon(ply, class) then return false, "rules.cannot_drop_loadout" end

	local allowed, reason = Events:Query("CanDropWeapon", ply, weapon)
	if allowed == false then return false, reason or "rules.cannot_drop" end

	return true
end

function Rules:DropWeapon(ply, weapon)
	local ok, problem = self:CanDropWeapon(ply, weapon)
	if not ok then return false, problem end

	local name = weapon:GetPrintName()

	if Events:Query("DropWeapon", ply, weapon) ~= true then
		ply:DropWeapon(weapon)
	end

	Events:Emit("PlayerDroppedWeapon", ply, weapon)

	return true, "rules.dropped", name
end

MODULE:Command("drop", {
	aliases = {"dropweapon", "weapondrop"},
	description = "Drop the weapon you are holding.",
	playerOnly = true,
	cooldown = 1,
	run = function(ply)
		if not Config:Get("rules.dropWeapons") or not ply:Alive() then
			Commands:Reply(ply, "error", ply:Alive() and "rules.drop_disabled" or "core.must_be_alive")

			return
		end

		local ok, phrase, detail = Rules:DropWeapon(ply, ply:GetActiveWeapon())

		Commands:Reply(ply, ok and "info" or "error", phrase, detail)
	end,
})

MODULE:Hook("DoPlayerDeath", "drop-weapon-on-death", function(ply)
	if not Config:Get("rules.dropOnDeath") then return end

	Rules:DropWeapon(ply, ply:GetActiveWeapon())
end)

Config:Bind("rules.undroppable", "rules/undroppable", function(classes)
	undroppable = {exact = {}, prefixes = {}}

	for _, class in ipairs(classes) do
		local lowered = string.lower(class)

		if string.sub(lowered, -1) == WILDCARD then
			table.insert(undroppable.prefixes, string.sub(lowered, 1, -2))
		else
			undroppable.exact[lowered] = true
		end
	end
end)
