local preferences = DarkRP.Services:Get("Preferences")

if preferences then
	preferences:Define("chat.customBox", {
		type = "boolean",
		default = true,
		category = "chat",
		label = "chat.pref_box",
	})

	preferences:Define("chat.fadeTime", {
		type = "number",
		default = 10,
		min = 3,
		max = 30,
		category = "chat",
		label = "chat.pref_fade",
	})

	preferences:Define("chat.mentionSound", {
		type = "boolean",
		default = true,
		category = "chat",
		label = "chat.pref_mention_sound",
	})

	preferences:Define("chat.timestamps", {
		type = "boolean",
		default = false,
		category = "chat",
		label = "chat.pref_timestamps",
	})

	preferences:Define("chat.show.ooc", {
		type = "boolean",
		default = true,
		category = "chat",
		label = "chat.pref_ooc",
	})

	preferences:Define("chat.show.advert", {
		type = "boolean",
		default = true,
		category = "chat",
		label = "chat.pref_advert",
	})
end
