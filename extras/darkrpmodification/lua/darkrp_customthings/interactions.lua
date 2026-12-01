local Interactions = DarkRP.Interactions

local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local TIP_AMOUNT = 5
local TIP_ORDER = 15
local TIP_COOLDOWN = 3

Interactions:Register("custom.tip", {
	label = "custom.tip",
	target = "player",
	order = TIP_ORDER,
	cooldown = TIP_COOLDOWN,
	filter = function(ply) return Economy:CanAfford(ply, TIP_AMOUNT) end,
	action = function(ply, target)
		local ok, problem = Economy:Pay(ply, target, TIP_AMOUNT, {source = "tip"})

		if not ok then
			DarkRP.Commands:Reply(ply, "error", problem)

			return
		end

		DarkRP.Commands:Reply(target, "success", "custom.tipped", ply:Nick(), Currency:FormatMajor(TIP_AMOUNT))
	end,
})
