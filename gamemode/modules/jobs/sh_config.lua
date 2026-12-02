local MODULE = DarkRP.Modules:Get("jobs")

local function jobs(key, definition)
	definition.category = "jobs"
	MODULE:Config("jobs." .. key, definition)
end

jobs("default", {
	type = "string",
	default = "citizen",
	replicated = true,
	description = "Job every player starts with.",
})

jobs("changeCooldown", {
	type = "duration",
	default = 10,
	min = 0,
	description = "Seconds a player must wait between job changes.",
})

jobs("respawnOnChange", {
	type = "boolean",
	default = false,
	description = "Respawn players when they change job instead of re-equipping them in place.",
})

jobs("announceChanges", {
	type = "boolean",
	default = true,
	description = "Tell everyone when a player changes job.",
})

jobs("defaultWeapons", {
	type = "list",
	default = {"darkrp_keys", "weapon_physgun", "weapon_physcannon", "gmod_tool", "gmod_camera"},
	description = "Weapons every job spawns with.",
})

jobs("paydayInterval", {
	type = "duration",
	default = 300,
	min = 30,
	replicated = true,
	description = "Seconds between salary payments.",
})

jobs("resetOnDeath", {
	type = "boolean",
	default = true,
	description = "Return players to the default job when they die in a job marked resetOnDeath.",
})

jobs("persistJob", {
	type = "boolean",
	default = false,
	description = "Put returning players back into the job they last held.",
})

jobs("voteDuration", {
	type = "duration",
	default = 20,
	min = 5,
	description = "Seconds a vote for a job stays open.",
})

jobs("voteCooldown", {
	type = "duration",
	default = 60,
	min = 0,
	description = "Seconds a player must wait before asking for another job vote.",
})

jobs("demoteDuration", {
	type = "duration",
	default = 20,
	min = 5,
	description = "Seconds a demotion vote stays open.",
})

jobs("demoteCooldown", {
	type = "duration",
	default = 120,
	min = 0,
	description = "Seconds a player must wait before starting another demotion vote.",
})

jobs("demoteBanTime", {
	type = "duration",
	default = 120,
	min = 0,
	description = "Seconds a demoted player is kept out of the job they were demoted from.",
})

jobs("demoteReasonLength", {
	type = "integer",
	default = 4,
	min = 0,
	description = "Shortest reason accepted for a demotion vote.",
})

jobs("keepLicense", {
	type = "boolean",
	default = false,
	description = "Let players keep a granted gun licence when they change job.",
})

jobs("licenseRange", {
	type = "number",
	default = 200,
	min = 32,
	description = "Distance within which a gun licence can be handed over.",
})

jobs("licenseRequestTime", {
	type = "duration",
	default = 20,
	min = 5,
	description = "Seconds an official has to answer a request for a gun licence.",
})

jobs("licenseRequestCooldown", {
	type = "duration",
	default = 30,
	min = 0,
	description = "Seconds a player must wait before asking for a gun licence again.",
})

jobs("licenseVoteStrips", {
	type = "boolean",
	default = true,
	description = "Take the weapons of a player whose gun licence is voted away and hand back their job loadout.",
})
