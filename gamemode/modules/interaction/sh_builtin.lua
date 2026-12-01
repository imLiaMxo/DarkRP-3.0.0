local Interactions = DarkRP.Interactions

local team = team
local PAY_ORDER = 20
local IDENTIFY_ORDER = 80
local PROFILE_ORDER = 90
local IDENTIFY_COOLDOWN = 2

local function isAlive(_, target)
	return target:Alive()
end

if DarkRP.Services:Get("Economy") then
	Interactions:Register("interaction.pay", {
		label = "interaction.pay",
		target = "player",
		order = PAY_ORDER,
		prompt = {type = "money", title = "interaction.pay_title", label = "interaction.pay_label"},
		filter = isAlive,
		action = function(ply, target, amount)
			DarkRP.Economy.PayWithinRange(ply, target, amount)
		end,
	})
end

Interactions:Register("interaction.identify", {
	label = "interaction.identify",
	target = "player",
	order = IDENTIFY_ORDER,
	cooldown = IDENTIFY_COOLDOWN,
	filter = isAlive,
	action = function(ply, target)
		DarkRP.Commands:Reply(ply, "info", "interaction.identified", target:Nick(), team.GetName(target:Team()))
	end,
})

Interactions:Register("interaction.profile", {
	label = "interaction.profile",
	target = "player",
	order = PROFILE_ORDER,
	clientAction = function(target)
		Interactions:OpenProfile(target)
	end,
})
