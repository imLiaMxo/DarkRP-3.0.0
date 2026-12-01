local MODULE = DarkRP.Modules:Get("legacy")
local Legacy = DarkRP.Legacy

local Lang = DarkRP.Lang
local PREFIX = "legacy."

local COMMON_PHRASES = {
	cant_afford = "You cannot afford this.",
	need_admin = "You need admin privileges in order to be able to %s.",
	need_sadmin = "You need super admin privileges in order to be able to %s.",
	incorrect_job = "You do not have the right job to %s.",
	unable = "You are unable to %s: %s",
	disabled = "%s is disabled. %s",
	limit = "You have reached the %s limit.",
	have_to_wait = "You need to wait another %d seconds before using %s.",
	must_be_looking_at = "You need to be looking at a %s.",
	could_not_find = "Could not find %s.",
	invalid_x = "Invalid %s. %s",
	you_bought = "You have bought %s for %s%s.",
	you_gave = "You gave %s %s.",
	has_given = "%s has given you %s.",
	arrested = "arrested",
	wanted_by_police = "%s is wanted by the police.\nReason: %s\nOrdered by: %s",
	job = "Job: %s",
	salary = "Salary: %s%s",
	wallet = "Wallet: %s%s",
	door = "door",
	vehicle = "vehicle",
	player = "player",
	price = "Price: %s%d",
	x_teambanned_y = "%s has banned %s from being a %s for %s minutes.",
	no_privilege = "You do not have the right privileges to perform this action.",
}

local function install(language, phrases)
	local prefixed = {}

	for key, text in pairs(phrases) do
		prefixed[PREFIX .. key] = text
	end

	Lang:Add(language, prefixed)
end

install("en", COMMON_PHRASES)

function DarkRP.getPhrase(name, ...)
	local key = PREFIX .. tostring(name)

	if Lang:Has(key) then return Lang:Get(key, ...) end
	if Lang:Has(name) then return Lang:Get(name, ...) end

	return nil
end

function DarkRP.addLanguage(language, phrases)
	install(language, phrases)
end

function DarkRP.addPhrase(language, name, phrase)
	install(language, {[name] = phrase})
end

function DarkRP.getMissingPhrases()
	return ""
end

Legacy.PHRASE_PREFIX = PREFIX

MODULE:Phrases("en", {
	["legacy.migrate_start"] = "Importing DarkRP 2 data%s...",
	["legacy.migrate_none"] = "No DarkRP 2 tables were found in this database.",
	["legacy.migrate_players"] = "Players: %d imported, %d already present, %d could not be identified.",
	["legacy.migrate_doors"] = "Doors: %d settings imported.",
	["legacy.migrate_jail"] = "Jail positions: %d imported.",
	["legacy.migrate_done"] = "Import finished.",
	["legacy.migrate_dry"] = " (dry run, nothing will be written)",
	["economy.reason.legacy_migration"] = "Imported balance",
})
