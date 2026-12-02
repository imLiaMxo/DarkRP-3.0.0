local MODULE = DarkRP.Modules:Get("dpp")
local DPP = DarkRP.DPP

local ACTION_SETTINGS = {
	physgun = {protect = true, world = false, tool = "the physics gun"},
	gravgun = {protect = true, world = true, tool = "the gravity gun"},
	tool = {protect = true, world = false, tool = "the tool gun and context menu"},
	use = {protect = false, world = true, tool = "the use key"},
	damage = {protect = true, world = true, tool = "weapons and other damage"},
}

local PERMISSIONS = {
	{"dpp.spawn.props", "Spawn props.", "user"},
	{"dpp.spawn.ragdolls", "Spawn ragdolls.", "admin"},
	{"dpp.spawn.effects", "Spawn effects.", "admin"},
	{"dpp.spawn.entities", "Spawn scripted entities from the spawn menu.", "admin"},
	{"dpp.spawn.weapons", "Spawn or give weapons from the spawn menu.", "admin"},
	{"dpp.spawn.npcs", "Spawn NPCs.", "admin"},
	{"dpp.spawn.vehicles", "Spawn vehicles from the spawn menu.", "admin"},
	{"dpp.spawn.restricted", "Spawn entity classes that are reserved for the gamemode.", "superadmin"},
	{"dpp.tools", "Use the tool gun.", "user"},
	{"dpp.tools.restricted", "Use tools that are restricted by the server.", "admin"},
	{"dpp.properties.restricted", "Use context menu properties that are restricted by the server.", "admin"},
	{"dpp.drive", "Drive entities from the context menu.", "admin"},
	{"dpp.touch.others", "Move, edit and damage entities owned by other players.", "admin"},
	{"dpp.touch.players", "Pick up players with the physics gun.", "admin"},
	{"dpp.touch.world", "Move and edit entities that belong to the map.", "superadmin"},
	{"dpp.limits.bypass", "Ignore the prop limit, the spawn cooldown and anti-spam.", "superadmin"},
	{"dpp.cleanup", "Remove the entities of other players.", "admin"},
	{"dpp.manage", "Change the blocked model list in game.", "superadmin"},
}

local function dpp(key, definition)
	definition.category = "dpp"
	MODULE:Config("dpp." .. key, definition)
end

for _, permission in ipairs(PERMISSIONS) do
	MODULE:Permission(permission[1], {description = permission[2], default = permission[3]})
end

dpp("enabled", {
	type = "boolean",
	default = true,
	description = "Enable touch protection. Turn it off when another prop protection addon is installed.",
})

for _, action in ipairs(DPP.ACTIONS) do
	local settings = ACTION_SETTINGS[action]

	dpp(action .. ".protect", {
		type = "boolean",
		default = settings.protect,
		description = string.format("Protect entities from other players using %s on them.", settings.tool),
	})

	dpp(action .. ".world", {
		type = "boolean",
		default = settings.world,
		description = string.format("Let every player use %s on entities that belong to the map.", settings.tool),
	})
end

dpp("buddies", {
	type = "boolean",
	default = true,
	replicated = true,
	description = "Let players share their entities with buddies.",
})

dpp("checkConstrained", {
	type = "boolean",
	default = true,
	description = "Refuse to move or edit a contraption that contains entities the player may not touch.",
})

dpp("gravgunPunt", {
	type = "boolean",
	default = false,
	description = "Allow launching entities with the gravity gun.",
})

dpp("propDamage", {
	type = "boolean",
	default = false,
	description = "Let physics props hurt players. Off stops prop killing.",
})

dpp("ghostHeld", {
	type = "boolean",
	default = true,
	description = "Props carried with the physics gun pass through players, so they cannot be used to push or trap them.",
})

dpp("propLimit", {
	type = "integer",
	default = 50,
	min = 0,
	description = "Props a player may own at once. Zero is unlimited.",
})

dpp("groupPropLimits", {
	type = "map",
	default = {},
	description = "Prop limit overrides keyed by permission group id.",
})

dpp("spawnCooldown", {
	type = "number",
	default = 0.3,
	min = 0,
	max = 10,
	description = "Seconds a player must wait between spawns.",
})

dpp("antispam.enabled", {
	type = "boolean",
	default = true,
	description = "Ghost or refuse props that are spawned too quickly or are very large.",
})

dpp("antispam.ghostAfter", {
	type = "integer",
	default = 2,
	min = 1,
	description = "Rapid spawns after which new props appear ghosted until their owner touches them.",
})

dpp("antispam.denyAfter", {
	type = "integer",
	default = 6,
	min = 1,
	description = "Rapid spawns after which new props are refused.",
})

dpp("antispam.decay", {
	type = "number",
	default = 3,
	min = 0.1,
	max = 60,
	description = "Rapid spawns forgiven per second.",
})

dpp("antispam.bigPropVolume", {
	type = "number",
	default = 100000,
	min = 0,
	description = "Volume above which a prop counts as big and spawns ghosted. Zero disables it.",
})

dpp("antispam.bigPropWait", {
	type = "duration",
	default = 1,
	min = 0,
	description = "Seconds a player waits between big props.",
})

dpp("blockedModels", {
	type = "list",
	replicated = true,
	default = {
		"models/cranes/crane_frame.mdl",
		"models/props_c17/oildrum001_explosive.mdl",
		"models/props_junk/gascan001a.mdl",
		"models/props_junk/propane_tank001a.mdl",
		"models/props_phx/amraam.mdl",
		"models/props_phx/ball.mdl",
		"models/props_phx/cannonball.mdl",
		"models/props_phx/misc/flakshell_big.mdl",
		"models/props_phx/mk-82.mdl",
		"models/props_phx/oildrum001_explosive.mdl",
		"models/props_phx/torpedo.mdl",
		"models/props_phx/ww2bomb.mdl",
		"models/props_combine/combinetrain01a.mdl",
		"models/props_canal/canal_bridge01.mdl",
	},
	description = "Models nobody may spawn.",
})

dpp("modelWhitelist", {
	type = "boolean",
	default = false,
	replicated = true,
	description = "Treat the model list as the only models that may be spawned.",
})

dpp("blockedEntities", {
	type = "list",
	default = {"darkrp_*"},
	description = "Entity classes that need the dpp.spawn.restricted permission, also inside duplications. A trailing * matches a prefix.",
})

dpp("dupeWeapons", {
	type = "boolean",
	default = false,
	description = "Allow duplications that contain weapons.",
})

dpp("blockedTools", {
	type = "list",
	default = {"creator", "duplicator", "dynamite", "ignite"},
	description = "Tools that need the dpp.tools.restricted permission.",
})

dpp("allowedTools", {
	type = "list",
	default = {},
	description = "When not empty, every tool outside this list needs the dpp.tools.restricted permission.",
})

dpp("allowedProperties", {
	type = "list",
	default = {"remover", "extinguish", "keepupright", "gravity", "collision", "skin", "bodygroups"},
	description = "Context menu properties everyone may use on their own entities. The rest need the dpp.properties.restricted permission.",
})

dpp("cleanupDelay", {
	type = "duration",
	default = 120,
	min = 0,
	description = "Seconds after a disconnect before a player's entities are cleaned up. Zero keeps them.",
})

dpp("cleanupMode", {
	type = "enum",
	options = {"remove", "freeze"},
	default = "remove",
	description = "Whether the entities of a disconnected player are removed or frozen in place.",
})

dpp("cleanupStaff", {
	type = "boolean",
	default = true,
	description = "Also clean up the entities of staff who disconnect.",
})

dpp("ownerDisplayRange", {
	type = "number",
	default = 600,
	min = 0,
	replicated = true,
	description = "Distance at which the owner of the entity you aim at is shown while holding a building tool. Zero disables it.",
})
