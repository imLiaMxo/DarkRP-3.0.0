return {
	id = "voice",
	name = "Voice",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Range based proximity voice with whisper, talk and shout modes and radio voice.",
	dependencies = {playerdata = ">=1.0.0", permissions = ">=1.0.0"},
	optional = {
		jobs = ">=1.0.0",
		chat = ">=1.0.0",
		interface = ">=1.0.0",
		preferences = ">=1.0.0",
		hud = ">=1.0.0",
	},
	files = {"sh_config.lua", "sh_voice.lua", "sv_voice.lua"},
}
