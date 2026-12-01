local MODULE = DarkRP.Modules:Get("trading")
local Trading = DarkRP.Trading

local Commands = DarkRP.Commands

local function report(ply, ok, problem)
	if ok or not problem then return end

	Commands:Reply(ply, "error", problem)
end

MODULE:Receive("trading/respond", function(ply, requester, accept)
	Trading:Respond(ply, requester, accept)
end)

MODULE:Receive("trading/offer-item", function(ply, slot, amount)
	report(ply, Trading:SetItem(ply, slot, amount))
end)

MODULE:Receive("trading/offer-money", function(ply, amount)
	report(ply, Trading:SetMoney(ply, amount))
end)

MODULE:Receive("trading/ready", function(ply, ready)
	report(ply, Trading:SetReady(ply, ready))
end)

MODULE:Receive("trading/confirm", function(ply)
	local session = Trading:GetSession(ply)
	if not session then return end

	local own, theirs = session.offers[ply], session.offers[Trading:PartnerOf(session, ply)]

	if not own.ready or not theirs.ready then
		Commands:Reply(ply, "error", "trading.need_ready")

		return
	end

	Trading:Confirm(ply)
end)

MODULE:Receive("trading/cancel", function(ply)
	Trading:Leave(ply, "trading.cancelled_by", ply:Nick())
end)

MODULE:Command("trade", {
	description = "Ask a nearby player to trade.",
	playerOnly = true,
	cooldown = 1,
	args = {{name = "target", type = "player"}},
	run = function(ply, args)
		Trading:Request(ply, args.target)
	end,
})
