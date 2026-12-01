return {
	id = "devtools",
	name = "Developer Tools",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Console commands, live log streaming, profiling reports and state dumps for developers.",
	dependencies = {permissions = ">=1.0.0", interface = ">=1.0.0"},
	optional = {audit = ">=1.0.0", playerdata = ">=1.0.0", economy = ">=1.0.0", notifications = ">=1.0.0"},
	files = {"sh_devtools.lua", "sh_phrases.lua", "sv_dev.lua"},
}
