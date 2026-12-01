return {
	id = "example",
	name = "Example",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "You",
	description = "A starting point for a DarkRP module.",
	dependencies = {playerdata = ">=1.0.0", permissions = ">=1.0.0", economy = ">=1.0.0"},
	optional = {interface = ">=1.0.0", interaction = ">=1.0.0", world = ">=1.0.0"},
	files = {"sh_config.lua", "sh_messages.lua", "sv_service.lua"},
}
