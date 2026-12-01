local preferences = DarkRP.Services:Get("Preferences")

if preferences then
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
