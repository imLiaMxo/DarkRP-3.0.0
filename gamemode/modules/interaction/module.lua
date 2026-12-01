return {
	id = "interaction",
	name = "Interaction",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Central registry of context-sensitive actions for whatever the player is looking at.",
	dependencies = {playerdata = ">=1.0.0", permissions = ">=1.0.0", interface = ">=1.0.0"},
	optional = {economy = ">=1.0.0", hud = ">=1.0.0", preferences = ">=1.0.0", notifications = ">=1.0.0"},
	files = {
		"sh_config.lua",
		"sh_interactions.lua",
		"sh_messages.lua",
		"sh_builtin.lua",
		"sv_interactions.lua",
		"cl_interactions.lua",
		"cl_focus.lua",
	},
}
