local MODULE = DarkRP.Modules:Get("interaction")

local DEFAULT_KEY = KEY_G

MODULE:Config("interaction.range", {
	type = "number",
	default = 110,
	min = 16,
	max = 2000,
	replicated = true,
	category = "interaction",
	description = "Default distance within which a target can be interacted with.",
})

MODULE:Config("interaction.rangeTolerance", {
	type = "number",
	default = 24,
	min = 0,
	max = 256,
	category = "interaction",
	description = "Extra distance the server allows to absorb latency and movement.",
})

MODULE:Config("interaction.requireSight", {
	type = "boolean",
	default = true,
	category = "interaction",
	description = "Reject interactions when world geometry is between the player and the target.",
})

MODULE:Phrases("en", {
	["interaction.pay"] = "Pay",
	["interaction.profile"] = "View profile",
	["interaction.identify"] = "Identify",
	["interaction.unknown"] = "That action does not exist.",
	["interaction.unavailable"] = "You cannot do that right now.",
	["interaction.blocked"] = "Something is in the way.",
	["interaction.invalid_input"] = "That is not a valid value.",
	["interaction.menu_title"] = "Interact",
	["interaction.menu_entry"] = "%d.  %s",
	["interaction.prompt_hint"] = "[%s]  %s",
	["interaction.prompt_more"] = "+%d more",
	["interaction.pay_title"] = "Pay",
	["interaction.pay_label"] = "Amount to hand over",
	["interaction.identified"] = "This is %s, %s.",
	["interaction.profile_title"] = "Profile",
	["interaction.profile_name"] = "Name",
	["interaction.profile_job"] = "Occupation",
	["interaction.profile_group"] = "Group",
	["interaction.pref_key"] = "Interaction menu key",
	["interaction.pref_quick"] = "Run the action straight away when only one is available",
	["interaction.pref_prompt"] = "Show available actions near the crosshair",
})

local preferences = DarkRP.Services:Get("Preferences")

if preferences then
	preferences:Define("interaction.key", {
		type = "key",
		default = DEFAULT_KEY,
		category = "controls",
		label = "interaction.pref_key",
	})

	preferences:Define("interaction.quick", {
		type = "boolean",
		default = true,
		category = "controls",
		label = "interaction.pref_quick",
	})

	preferences:Define("interaction.prompt", {
		type = "boolean",
		default = true,
		category = "hud",
		label = "interaction.pref_prompt",
	})
end
