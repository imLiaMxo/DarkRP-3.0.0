local MODULE = DarkRP.Modules:Get("crafting")
local Crafting = MODULE:Service("Crafting")

local Net = DarkRP.Net
local Lang = DarkRP.Lang
local Events = DarkRP.Events
local Config = DarkRP.Config
local STATION_LENGTH = 32
local DEFAULT_TIME = 0

Crafting.recipes = Crafting.recipes or {}
Crafting.order = Crafting.order or {}
Crafting.stations = Crafting.stations or {}
Crafting.stationClasses = Crafting.stationClasses or {}

MODULE:Config("crafting.stationRange", {
	type = "number",
	default = 150,
	min = 32,
	replicated = true,
	category = "crafting",
	description = "Distance a player must stay within while using a crafting station.",
})

MODULE:Config("crafting.moveTolerance", {
	type = "number",
	default = 80,
	min = 0,
	category = "crafting",
	description = "Distance a player may move while crafting by hand before the job is cancelled.",
})

MODULE:Config("crafting.timeScale", {
	type = "number",
	default = 1,
	min = 0,
	max = 10,
	replicated = true,
	category = "crafting",
	description = "Multiplier applied to every recipe's crafting time.",
})

MODULE:Config("crafting.workbenchModel", {
	type = "string",
	default = "models/props_wasteland/controlroom_desk001b.mdl",
	category = "crafting",
	description = "Model used by workbenches.",
})

Net:Define("crafting/open", {fields = {Net.String(STATION_LENGTH), Net.EntityIndex}})
Net:Define("crafting/progress", {fields = {Net.LooseId, Net.Float, Net.Bool, Net.Bool}})

Net:Define("crafting/craft", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Id, Net.EntityIndex},
	burst = 3,
	refill = 1,
})

Net:Define("crafting/cancel", {
	to = "server",
	burst = 3,
	refill = 1,
})

local function normalizeEntries(entries)
	local normalized = {}

	for _, entry in ipairs(entries or {}) do
		normalized[#normalized + 1] = {
			item = entry.item or entry[1],
			amount = math.max(math.floor(entry.amount or entry[2] or 1), 1),
		}
	end

	return normalized
end

function Crafting:RegisterStation(id, definition)
	definition.id = id
	self.stations[id] = definition

	for _, class in ipairs(definition.classes or {}) do
		self.stationClasses[class] = id
	end
end

function Crafting:GetStation(id)
	return self.stations[id]
end

function Crafting:StationOf(entity)
	if not IsValid(entity) then return nil end

	return self.stationClasses[entity:GetClass()]
end

local function mergeEntries(entries)
	local merged, byItem = {}, {}

	for _, entry in ipairs(entries) do
		local existing = byItem[entry.item]

		if existing then
			existing.amount = existing.amount + entry.amount
		else
			byItem[entry.item] = entry
			merged[#merged + 1] = entry
		end
	end

	return merged
end

function Crafting:RegisterRecipe(id, definition)
	definition.id = id
	definition.name = definition.name or id
	definition.inputs = mergeEntries(normalizeEntries(definition.inputs))
	definition.outputs = normalizeEntries(definition.outputs)
	definition.tools = definition.tools or {}
	definition.time = math.max(definition.time or DEFAULT_TIME, 0)

	if not self.recipes[id] then
		self.order[#self.order + 1] = id
	end

	self.recipes[id] = definition
	Net:Intern(id)
	Events:Emit("RecipeRegistered", definition)

	return definition
end

function Crafting:RemoveRecipe(id)
	if not self.recipes[id] then return end

	self.recipes[id] = nil

	for index, known in ipairs(self.order) do
		if known == id then
			table.remove(self.order, index)

			return
		end
	end
end

function Crafting:GetRecipe(id)
	return self.recipes[id]
end

function Crafting:GetRecipes(station)
	local list = {}

	for _, id in ipairs(self.order) do
		local recipe = self.recipes[id]

		if recipe.station == station then
			list[#list + 1] = recipe
		end
	end

	return list
end

function Crafting:GetName(recipe)
	return Lang:Has(recipe.name) and Lang:Get(recipe.name) or recipe.name
end

local function hasAnyFlag(jobs, ply, flags)
	for _, flag in ipairs(flags) do
		if jobs:HasFlag(ply, flag) then return true end
	end

	return false
end

local function hasJob(jobs, ply, allowed)
	local job = jobs:Of(ply)

	for _, id in ipairs(allowed) do
		if job and job.id == id then return true end
	end

	return false
end

function Crafting:IsAllowed(ply, recipe)
	local jobs = DarkRP.Services:Get("Jobs")
	if not jobs then return true end

	if recipe.jobs and not hasJob(jobs, ply, recipe.jobs) then return false end
	if recipe.flags and not hasAnyFlag(jobs, ply, recipe.flags) then return false end

	return true
end

function Crafting:Duration(recipe)
	return recipe.time * Config:Get("crafting.timeScale")
end

Crafting:RegisterStation("workbench", {
	name = "crafting.station_workbench",
	classes = {"darkrp_workbench"},
})

MODULE:Phrases("en", {
	["crafting.title"] = "Crafting",
	["crafting.station_workbench"] = "Workbench",
	["crafting.workbench_label"] = "Workbench",
	["crafting.craft"] = "Craft",
	["crafting.cancel"] = "Cancel",
	["crafting.requires"] = "Needs: %s",
	["crafting.tools"] = "Tools: %s",
	["crafting.makes"] = "Makes: %s",
	["crafting.seconds"] = "%ss",
	["crafting.none"] = "There is nothing you can make here.",
	["crafting.unknown_recipe"] = "That recipe does not exist.",
	["crafting.busy"] = "You are already crafting something.",
	["crafting.not_allowed"] = "You do not know how to make that.",
	["crafting.need_station"] = "You need to be at a %s to make that.",
	["crafting.missing_item"] = "You are missing %s.",
	["crafting.missing_tool"] = "You need a %s to make that.",
	["crafting.no_room"] = "You do not have room for what that makes.",
	["crafting.started"] = "Crafting %s...",
	["crafting.finished"] = "You made %s.",
	["crafting.cancelled"] = "You stopped crafting.",
	["crafting.cancelled_moved"] = "You moved away and stopped crafting.",
	["crafting.not_crafting"] = "You are not crafting anything.",
	["crafting.recipe_lockpick"] = "Lockpick",
	["crafting.recipe_health_kit"] = "Health Kit",
	["crafting.recipe_armor"] = "Body Armour",
	["crafting.recipe_ammo_pistol"] = "Pistol Ammo",
	["crafting.recipe_ammo_smg"] = "SMG Ammo",
	["crafting.recipe_ammo_shotgun"] = "Shotgun Shells",
	["crafting.recipe_ammo_revolver"] = ".357 Rounds",
	["crafting.recipe_crowbar"] = "Crowbar",
	["crafting.recipe_pistol"] = "9mm Pistol",
})
