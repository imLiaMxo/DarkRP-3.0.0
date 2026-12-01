return {
	id = "property",
	name = "Property",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Ownable doors and vehicles, co-owners, door groups, keys and property tax.",
	dependencies = {playerdata = ">=1.0.0", permissions = ">=1.0.0", economy = ">=1.0.0"},
	optional = {jobs = ">=1.0.0", interaction = ">=1.0.0", interface = ">=1.0.0", hud = ">=1.0.0", notifications = ">=1.0.0"},
	files = {
		"sh_config.lua",
		"sh_phrases.lua",
		"sh_property.lua",
		"sh_messages.lua",
		"sv_property.lua",
		"sv_persistence.lua",
	},
}
