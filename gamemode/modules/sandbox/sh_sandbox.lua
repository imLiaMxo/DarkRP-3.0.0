local MODULE = DarkRP.Modules:Get("sandbox")
local Sandbox = MODULE:Service("Sandbox")

Sandbox.SPAWN_NODES = {
	props = "sandbox.spawn.props",
	ragdolls = "sandbox.spawn.ragdolls",
	effects = "sandbox.spawn.effects",
	entities = "sandbox.spawn.entities",
	weapons = "sandbox.spawn.weapons",
	npcs = "sandbox.spawn.npcs",
	vehicles = "sandbox.spawn.vehicles",
}

local function sandbox(key, definition)
	definition.category = "sandbox"
	MODULE:Config("sandbox." .. key, definition)
end

MODULE:Permission("sandbox.spawn.props", {description = "Spawn props.", default = "user"})
MODULE:Permission("sandbox.spawn.ragdolls", {description = "Spawn ragdolls.", default = "admin"})
MODULE:Permission("sandbox.spawn.effects", {description = "Spawn effects.", default = "admin"})
MODULE:Permission("sandbox.spawn.entities", {description = "Spawn scripted entities from the spawn menu.", default = "admin"})
MODULE:Permission("sandbox.spawn.weapons", {description = "Spawn or give weapons from the spawn menu.", default = "admin"})
MODULE:Permission("sandbox.spawn.npcs", {description = "Spawn NPCs.", default = "admin"})
MODULE:Permission("sandbox.spawn.vehicles", {description = "Spawn vehicles from the spawn menu.", default = "admin"})
MODULE:Permission("sandbox.spawn.restricted", {description = "Spawn entity classes that are reserved for the gamemode.", default = "superadmin"})
MODULE:Permission("sandbox.tools", {description = "Use the tool gun.", default = "user"})
MODULE:Permission("sandbox.tools.restricted", {description = "Use tools that are restricted by the server.", default = "admin"})
MODULE:Permission("sandbox.properties.restricted", {description = "Use context menu properties that are restricted by the server.", default = "admin"})
MODULE:Permission("sandbox.drive", {description = "Drive entities from the context menu.", default = "admin"})
MODULE:Permission("sandbox.touch.others", {description = "Move and edit entities owned by other players.", default = "admin"})
MODULE:Permission("sandbox.touch.players", {description = "Pick up players with the physics gun.", default = "admin"})
MODULE:Permission("sandbox.touch.world", {description = "Move and edit entities that belong to the map.", default = "superadmin"})
MODULE:Permission("sandbox.noclip", {description = "Use noclip.", default = "admin"})
MODULE:Permission("sandbox.limits.bypass", {description = "Ignore the prop limit and spawn cooldown.", default = "superadmin"})
MODULE:Permission("sandbox.cleanup", {description = "Remove the entities of other players.", default = "admin"})

sandbox("protection", {
	type = "boolean",
	default = true,
	description = "Enable the built-in touch protection. Disable it when a dedicated prop protection addon is installed.",
})

sandbox("protectMapEntities", {
	type = "boolean",
	default = true,
	description = "Stop players from moving or editing entities that belong to the map.",
})

sandbox("propLimit", {
	type = "integer",
	default = 50,
	min = 0,
	description = "Props a player may own at once. Zero is unlimited.",
})

sandbox("groupPropLimits", {
	type = "map",
	default = {},
	description = "Prop limit overrides keyed by permission group id.",
})

sandbox("spawnCooldown", {
	type = "number",
	default = 0.3,
	min = 0,
	max = 10,
	description = "Seconds a player must wait between spawns.",
})

sandbox("blockedModels", {
	type = "list",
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

sandbox("blockedTools", {
	type = "list",
	default = {"creator", "duplicator", "dynamite", "ignite"},
	description = "Tools that need the sandbox.tools.restricted permission.",
})

sandbox("allowedProperties", {
	type = "list",
	default = {"remover", "extinguish", "keepupright", "gravity", "collision", "skin", "bodygroups"},
	description = "Context menu properties everyone may use on their own entities. The rest need the sandbox.properties.restricted permission.",
})

sandbox("allowedTools", {
	type = "list",
	default = {},
	description = "When not empty, every tool outside this list needs the sandbox.tools.restricted permission.",
})

sandbox("blockedEntities", {
	type = "list",
	default = {"darkrp_*"},
	description = "Entity classes that need the sandbox.spawn.restricted permission. A trailing * matches a prefix.",
})

sandbox("cleanupDelay", {
	type = "duration",
	default = 120,
	min = 0,
	description = "Seconds after a disconnect before a player's entities are cleaned up. Zero keeps them.",
})

sandbox("cleanupMode", {
	type = "enum",
	options = {"remove", "freeze"},
	default = "remove",
	description = "Whether the entities of a disconnected player are removed or frozen in place.",
})

sandbox("fallbackLoadout", {
	type = "list",
	default = {"weapon_physgun", "weapon_physcannon", "gmod_tool", "gmod_camera"},
	description = "Tools given on spawn only while no jobs module is loaded.",
})

sandbox("allowSuicide", {
	type = "boolean",
	default = true,
	description = "Allow players to use the kill command.",
})

sandbox("realisticFallDamage", {
	type = "boolean",
	default = true,
	description = "Scale fall damage with the speed of the impact.",
})

sandbox("ownerDisplayRange", {
	type = "number",
	default = 600,
	min = 0,
	replicated = true,
	description = "Distance at which the owner of the entity you aim at is shown while holding a building tool. Zero disables it.",
})
