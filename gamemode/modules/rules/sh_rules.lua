local MODULE = DarkRP.Modules:Get("rules")

MODULE:Service("Rules")

local Net = DarkRP.Net
local MIN_SPEED = 1
local MAX_SPEED = 2000
local MAX_PROTECTION = 60
local MAX_RESPAWN = 120

local function rules(key, definition)
	definition.category = "rules"
	MODULE:Config("rules." .. key, definition)
end

local function speed(key, default, description)
	rules(key, {type = "number", default = default, min = MIN_SPEED, max = MAX_SPEED, description = description})
end

MODULE:Var("protectedUntil", {codec = Net.Float, private = true, default = 0})
MODULE:Var("respawnAt", {codec = Net.Float, private = true, default = 0})

MODULE:Permission("rules.noclip", {description = "Use noclip.", default = "admin"})

rules("spawnProtection", {
	type = "duration",
	default = 5,
	min = 0,
	max = MAX_PROTECTION,
	description = "Seconds a player cannot be hurt after spawning. Attacking ends it early. Zero disables it.",
})

speed("walkSpeed", 160, "Walking speed. A job can override it with walkSpeed.")
speed("runSpeed", 240, "Running speed. A job can override it with runSpeed.")
speed("arrestedSpeed", 120, "Walking and running speed while under arrest.")

rules("respawnTime", {
	type = "duration",
	default = 1,
	min = 0,
	max = MAX_RESPAWN,
	description = "Seconds a player must wait after dying before they can respawn.",
})

rules("sprays", {
	type = "boolean",
	default = true,
	description = "Allow players to use sprays.",
})

rules("deathView", {
	type = "enum",
	options = {"default", "firstperson", "black"},
	default = "default",
	replicated = true,
	description = "What a dead player sees: the usual camera, the view from their body, or a black screen.",
})

rules("dropWeapons", {
	type = "boolean",
	default = true,
	description = "Allow players to drop the weapon they are holding with the drop command.",
})

rules("dropOnDeath", {
	type = "boolean",
	default = false,
	description = "Drop the weapon a player was holding when they die.",
})

rules("undroppable", {
	type = "list",
	default = {"weapon_physgun", "weapon_physcannon", "gmod_tool", "gmod_camera", "weapon_fists", "darkrp_*"},
	description = "Weapon classes that can never be dropped. A trailing * matches a prefix. Weapons a job spawns with are never dropped either.",
})

rules("allowSuicide", {
	type = "boolean",
	default = true,
	description = "Allow players to use the kill command.",
})

rules("realisticFallDamage", {
	type = "boolean",
	default = true,
	description = "Scale fall damage with the speed of the impact.",
})

rules("fallbackLoadout", {
	type = "list",
	default = {"weapon_physgun", "weapon_physcannon", "gmod_tool", "gmod_camera"},
	description = "Tools given on spawn only while no jobs module is loaded.",
})
