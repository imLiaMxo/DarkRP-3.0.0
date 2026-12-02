local MODULE = DarkRP.Modules:Get("lottery")

MODULE:Phrases("en", {
	["lottery.disabled"] = "Lotteries are disabled on this server.",
	["lottery.running"] = "A lottery is already running.",
	["lottery.not_mayor"] = "Only the mayor can start a lottery.",
	["lottery.cost_range"] = "A ticket must cost between %s and %s.",
	["lottery.cooldown"] = "The next lottery can start in %s.",
	["lottery.blocked"] = "A lottery cannot be started right now.",
	["lottery.question"] = "There is a lottery! Buy a ticket for %s?",
	["lottery.started"] = "%s started a lottery. Tickets cost %s.",
	["lottery.entered"] = "You bought a lottery ticket for %s.",
	["lottery.won"] = "%s won the lottery and takes home %s!",
	["lottery.nobody"] = "Nobody entered the lottery.",
	["lottery.cancelled"] = "The lottery was cancelled and every ticket was refunded.",
	["economy.reason.lottery_ticket"] = "Lottery ticket",
	["economy.reason.lottery_win"] = "Lottery winnings",
	["economy.reason.lottery_refund"] = "Lottery refund",
	["economy.reason.lottery_cut"] = "Lottery proceeds",
})
