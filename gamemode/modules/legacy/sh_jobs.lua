local MODULE = DarkRP.Modules:Get("legacy")
local Legacy = DarkRP.Legacy

local Config = DarkRP.Config
local Defaults = DarkRP.Defaults
local ADMIN_ONLY = 1
local SUPERADMIN_ONLY = 2

local WEAPON_ALIASES = {
	keys = "darkrp_keys",
	arrest_stick = "darkrp_arrest_baton",
	unarrest_stick = "darkrp_unarrest_baton",
	door_ram = "darkrp_battering_ram",
	lockpick = "darkrp_lockpick",
	stunstick = "weapon_stunstick",
}

local DROPPED_WEAPONS = {pocket = true, weaponchecker = true, med_kit = true, weapon_keypadchecker = true}

local DEFAULT_TEAMS = {
	TEAM_CITIZEN = "citizen",
	TEAM_POLICE = "police",
	TEAM_GANG = "gangster",
	TEAM_MOB = "mobboss",
	TEAM_GUN = "gundealer",
	TEAM_MEDIC = "medic",
	TEAM_CHIEF = "chief",
	TEAM_MAYOR = "mayor",
	TEAM_HOBO = "hobo",
}

local DISABLED_ALIASES = {cp = "police"}

local PERMISSIONS = {
	[ADMIN_ONLY] = "legacy.job.admin",
	[SUPERADMIN_ONLY] = "legacy.job.superadmin",
}

local function jobs()
	return DarkRP.Services:Get("Jobs")
end

function Legacy:TranslateWeapons(classes)
	local translated = {}

	for _, class in ipairs(classes or {}) do
		if not DROPPED_WEAPONS[class] then
			translated[#translated + 1] = WEAPON_ALIASES[class] or class
		end
	end

	return translated
end

function Legacy:JobIdsFromTeams(teams)
	local service = jobs()
	local ids = {}

	if not service or teams == nil then return nil end

	for _, teamIndex in ipairs(istable(teams) and teams or {teams}) do
		local job = service:GetByTeam(teamIndex)

		if job then
			ids[#ids + 1] = job.id
		end
	end

	return ids
end

local function flagsFor(definition)
	local flags = {}

	if definition.mayor then
		flags.mayor = true
		flags.government = true
	end

	if definition.chief then
		flags.chief = true
		flags.police = true
		flags.government = true
	end

	for _, flag in ipairs({"medic", "hobo", "cook"}) do
		flags[flag] = definition[flag] or nil
	end

	return flags
end

local function convert(name, definition)
	local models = istable(definition.model) and definition.model or {definition.model}
	local requiredFrom = Legacy:JobIdsFromTeams(definition.NeedToChangeFrom)

	return {
		name = name,
		description = definition.description,
		color = definition.color,
		models = models,
		weapons = Legacy:TranslateWeapons(definition.weapons),
		command = definition.command,
		max = definition.max or 0,
		salary = definition.salary or 0,
		category = definition.category and Legacy:Slug(definition.category) or nil,
		sortOrder = definition.sortOrder,
		vote = definition.vote == true or definition.RequiresVote ~= nil,
		license = definition.hasLicense == true,
		permission = PERMISSIONS[definition.admin or 0],
		flags = flagsFor(definition),
		ammo = definition.ammo,
		customCheck = definition.customCheck,
		canDemote = definition.candemote,
		from = requiredFrom and #requiredFrom > 0 and requiredFrom or nil,
		legacy = definition,
	}
end

function Legacy:CreateJob(name, definition)
	local service = jobs()

	if not service then
		self:Unsupported("DarkRP.createJob", "the jobs module is not loaded")

		return 0
	end

	local id = self:Slug(definition.command or name)
	local job = service:Register(id, convert(name, definition))
	if not job then return 0 end

	definition.name = name
	definition.team = job.team
	self.jobs[job.team] = definition
	RPExtraTeams[job.team] = definition

	return job.team
end

function DarkRP.createJob(name, definition)
	Legacy:Deprecated("DarkRP.createJob", "DarkRP.Jobs:Register")

	return Legacy:CreateJob(name, definition)
end

function AddExtraTeam(name, definition)
	Legacy:Deprecated("AddExtraTeam", "DarkRP.Jobs:Register")

	return Legacy:CreateJob(name, definition)
end

function DarkRP.removeJob(teamIndex)
	local service = jobs()
	local job = service and service:GetByTeam(teamIndex)

	Legacy:Deprecated("DarkRP.removeJob", "DarkRP.Jobs:Remove")

	if not job then return end

	service:Remove(job.id)
	RPExtraTeams[teamIndex] = nil
end

function DarkRP.getJobByCommand(command)
	local service = jobs()
	local job = service and service:Find(command)

	if not job then return nil end

	return RPExtraTeams[job.team], job.team
end

function DarkRP.createCategory(definition)
	local service = jobs()

	Legacy:Deprecated("DarkRP.createCategory", "DarkRP.Jobs:RegisterCategory")

	if definition.categorises ~= "jobs" or not service then return end

	service:RegisterCategory(Legacy:Slug(definition.name), {
		name = definition.name,
		color = definition.color,
		sortOrder = definition.sortOrder,
	})
end

function DarkRP.getCategories()
	return {jobs = {}, entities = {}, shipments = {}, weapons = {}, vehicles = {}, ammo = {}}
end

function Legacy:MirrorDefaultJobs()
	local service = jobs()
	if not service then return end

	for legacyId, id in pairs(DISABLED_ALIASES) do
		if Defaults:IsDisabled("jobs", legacyId) then
			service:Remove(id)
		end
	end

	for global, id in pairs(DEFAULT_TEAMS) do
		local job = service:Get(id)

		if job and _G[global] == nil then
			_G[global] = job.team
			RPExtraTeams[job.team] = RPExtraTeams[job.team] or setmetatable({team = job.team}, {__index = job})
		end
	end
end

function Legacy:ApplyGamemodeFields()
	local service = jobs()
	local gamemode = GM or GAMEMODE

	if not service or not gamemode then return end

	local default = service:GetByTeam(gamemode.DefaultTeam or -1)

	if default then
		Config:Set("jobs.default", default.id)
	end

	for teamIndex, enabled in pairs(gamemode.CivilProtection or {}) do
		local job = enabled and service:GetByTeam(teamIndex)

		if job then
			job.flags.police = true
			job.flags.government = true
		end
	end
end

Legacy:MirrorDefaultJobs()

MODULE:On("Loaded", "apply-gamemode-fields", function()
	Legacy:ApplyGamemodeFields()
end, 10)

MODULE:On("PlayerJobLoadout", "legacy-loadout", function(ply, job)
	local definition = job.legacy

	if definition and definition.PlayerLoadout then
		definition.PlayerLoadout(ply)
	end
end)

MODULE:Hook("PlayerSpawn", "legacy-job-spawn", function(ply)
	local definition = Legacy.jobs[ply:Team()]

	if definition and definition.PlayerSpawn then
		definition.PlayerSpawn(ply)
	end
end)
