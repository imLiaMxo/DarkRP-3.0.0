local MODULE = DarkRP.Modules:Get("trading")
local Trading = MODULE:Service("Trading")

local Net = DarkRP.Net
local SLOT_BITS = 10
local AMOUNT_BITS = 16
local SERIAL_LENGTH = 16
local MAX_LINES = 63
local INTERACTION_ORDER = 30

Trading.MAX_LINES = MAX_LINES

MODULE:Config("trading.range", {
	type = "number",
	default = 200,
	min = 32,
	replicated = true,
	category = "trading",
	description = "Distance two players must stay within to trade.",
})

MODULE:Config("trading.requestTimeout", {
	type = "duration",
	default = 30,
	min = 5,
	category = "trading",
	description = "Seconds a trade request stays open.",
})

MODULE:Config("trading.sessionTimeout", {
	type = "duration",
	default = 300,
	min = 30,
	category = "trading",
	description = "Seconds before an unfinished trade is cancelled.",
})

MODULE:Config("trading.requestCooldown", {
	type = "number",
	default = 5,
	min = 0,
	category = "trading",
	description = "Seconds a player must wait between trade requests.",
})

MODULE:Config("trading.maxItems", {
	type = "integer",
	default = 24,
	min = 1,
	max = MAX_LINES,
	replicated = true,
	category = "trading",
	description = "Different stacks one player can offer in a single trade.",
})

local OfferLine = Net.Struct({
	{"slot", Net.UInt(SLOT_BITS)},
	{"amount", Net.UInt(AMOUNT_BITS)},
	{"item", Net.LooseId},
	{"durability", Net.Optional(Net.Float)},
	{"serial", Net.String(SERIAL_LENGTH)},
})

local OfferState = Net.Struct({
	{"lines", Net.Array(OfferLine, MAX_LINES)},
	{"money", Net.Money},
	{"ready", Net.Bool},
	{"confirmed", Net.Bool},
})

Net:Define("trading/request", {fields = {Net.PlayerIndex}})
Net:Define("trading/state", {fields = {Net.PlayerIndex, OfferState, OfferState}})
Net:Define("trading/end", {fields = {Net.Bool}})

Net:Define("trading/respond", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Player, Net.Bool},
	burst = 4,
	refill = 1,
})

Net:Define("trading/offer-item", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.UInt(SLOT_BITS), Net.UInt(AMOUNT_BITS)},
	burst = 10,
	refill = 5,
})

Net:Define("trading/offer-money", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Money},
	burst = 6,
	refill = 3,
})

Net:Define("trading/ready", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Bool},
	burst = 6,
	refill = 3,
})

Net:Define("trading/confirm", {
	to = "server",
	sequenced = true,
	alive = true,
	burst = 4,
	refill = 2,
})

Net:Define("trading/cancel", {
	to = "server",
	burst = 4,
	refill = 2,
})

MODULE:Phrases("en", {
	["trading.title"] = "Trade with %s",
	["trading.interaction"] = "Trade",
	["trading.your_offer"] = "Your offer",
	["trading.their_offer"] = "Their offer",
	["trading.your_items"] = "Your items",
	["trading.money"] = "Money: %s",
	["trading.set_money"] = "Offer money",
	["trading.ready"] = "Ready",
	["trading.not_ready"] = "Not ready",
	["trading.confirm"] = "Confirm trade",
	["trading.confirmed"] = "Confirmed",
	["trading.cancel"] = "Cancel",
	["trading.amount_title"] = "How many?",
	["trading.request_title"] = "Trade request",
	["trading.request_text"] = "%s wants to trade with you.",
	["trading.request_sent"] = "Trade request sent to %s.",
	["trading.request_declined"] = "%s declined your trade request.",
	["trading.request_expired"] = "That trade request has expired.",
	["trading.self"] = "You cannot trade with yourself.",
	["trading.busy"] = "One of you is already trading.",
	["trading.too_far"] = "You are too far apart to trade.",
	["trading.not_ready_target"] = "They cannot trade right now.",
	["trading.cooldown"] = "Wait a moment before sending another trade request.",
	["trading.not_trading"] = "You are not trading with anyone.",
	["trading.too_many"] = "You cannot offer any more items.",
	["trading.offer_changed"] = "An offer changed, so the trade was not completed.",
	["trading.need_ready"] = "Both of you must be ready first.",
	["trading.cancelled"] = "The trade was cancelled.",
	["trading.cancelled_by"] = "%s cancelled the trade.",
	["trading.cancelled_distance"] = "The trade was cancelled because you moved apart.",
	["trading.cancelled_timeout"] = "The trade took too long and was cancelled.",
	["trading.cancelled_death"] = "The trade was cancelled.",
	["trading.other_full"] = "%s does not have room for that.",
	["trading.completed"] = "Trade with %s completed.",
	["economy.reason.trade"] = "Trade",
})

local interactions = DarkRP.Services:Get("Interactions")

if interactions then
	interactions:Register("trading.trade", {
		label = "trading.interaction",
		target = "player",
		order = INTERACTION_ORDER,
		filter = function(_, target) return target:Alive() end,
		action = function(ply, target) DarkRP.Trading:Request(ply, target) end,
	})
end
