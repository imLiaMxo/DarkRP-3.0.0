local Police = DarkRP.Police

local ARREST_ORDER = 10
local RELEASE_ORDER = 11
local SEARCH_ORDER = 20
local CONFISCATE_ORDER = 21
local FINE_ORDER = 30
local WANTED_ORDER = 40
local UNWANTED_ORDER = 41
local WARRANT_ORDER = 50
local ACTION_COOLDOWN = 1

local function isOfficer(ply)
	return Police:IsOfficer(ply)
end

local function register(interactions)
	interactions:Register("police.arrest", {
		label = "police.interact_arrest",
		target = "player",
		order = ARREST_ORDER,
		cooldown = ACTION_COOLDOWN,
		filter = function(ply, target) return Police:MayArrest(ply, target) end,
		action = function(ply, target) Police:RequestArrest(ply, target) end,
	})

	interactions:Register("police.release", {
		label = "police.interact_release",
		target = "player",
		order = RELEASE_ORDER,
		cooldown = ACTION_COOLDOWN,
		filter = function(ply, target) return Police:CanRelease(ply) and Police:IsArrested(target) end,
		action = function(ply, target) Police:RequestRelease(ply, target) end,
	})

	interactions:Register("police.search", {
		label = "police.interact_search",
		target = "player",
		order = SEARCH_ORDER,
		cooldown = ACTION_COOLDOWN,
		filter = isOfficer,
		action = function(ply, target) Police:RequestSearch(ply, target) end,
	})

	interactions:Register("police.confiscate", {
		label = "police.interact_confiscate",
		target = "player",
		order = CONFISCATE_ORDER,
		cooldown = ACTION_COOLDOWN,
		filter = function(ply) return isOfficer(ply) and DarkRP.Services:Get("Inventory") ~= nil end,
		action = function(ply, target) Police:RequestConfiscate(ply, target) end,
	})

	interactions:Register("police.fine", {
		label = "police.interact_fine",
		target = "player",
		order = FINE_ORDER,
		cooldown = ACTION_COOLDOWN,
		filter = isOfficer,
		prompt = {type = "money", title = "police.interact_fine", label = "police.prompt_fine"},
		action = function(ply, target, input) Police:RequestFine(ply, target, input, "") end,
	})

	interactions:Register("police.wanted", {
		label = "police.interact_wanted",
		target = "player",
		order = WANTED_ORDER,
		cooldown = ACTION_COOLDOWN,
		filter = function(ply, target) return isOfficer(ply) and not Police:IsWanted(target) and not Police:IsArrested(target) end,
		prompt = {type = "text", title = "police.interact_wanted", label = "police.prompt_reason"},
		action = function(ply, target, input) Police:RequestWanted(ply, target, input) end,
	})

	interactions:Register("police.unwanted", {
		label = "police.interact_unwanted",
		target = "player",
		order = UNWANTED_ORDER,
		cooldown = ACTION_COOLDOWN,
		filter = function(ply, target) return isOfficer(ply) and Police:IsWanted(target) end,
		action = function(ply, target) Police:RequestUnwanted(ply, target) end,
	})

	interactions:Register("police.warrant", {
		label = "police.interact_warrant",
		target = "player",
		order = WARRANT_ORDER,
		cooldown = ACTION_COOLDOWN,
		filter = function(ply, target) return isOfficer(ply) and not Police:HasWarrant(target) end,
		prompt = {type = "text", title = "police.interact_warrant", label = "police.prompt_reason"},
		action = function(ply, target, input) Police:RequestWarrantFor(ply, target, input) end,
	})
end

local interactions = DarkRP.Services:Get("Interactions")

if interactions then
	register(interactions)
end
