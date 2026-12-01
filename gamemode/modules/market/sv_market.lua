local MODULE = DarkRP.Modules:Get("market")
local Market = DarkRP.Market

local Events = DarkRP.Events
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local REMOVE_HOOK = "darkrp-market-owned"

Market.owned = Market.owned or {}
Market.deliveries = Market.deliveries or {}

function Market:CountOwned(ply, entry)
	local counts = self.owned[ply:SteamID64()]

	return counts and counts[entry.id] or 0
end

function Market:Track(ply, entry, entity)
	local steamId = ply:SteamID64()
	local counts = self.owned[steamId] or {}

	counts[entry.id] = (counts[entry.id] or 0) + 1
	self.owned[steamId] = counts

	entity:CallOnRemove(REMOVE_HOOK, function()
		counts[entry.id] = math.max((counts[entry.id] or 1) - 1, 0)
	end)
end

function Market:RegisterDelivery(kind, delivery)
	self.deliveries[kind] = delivery
end

function Market:CanBuy(ply, entry)
	if not self:IsAllowed(ply, entry) then return false, "market.not_allowed" end

	local limited = entry.max and not Permissions:Has(ply, "market.manage")

	if limited and self:CountOwned(ply, entry) >= entry.max then return false, "market.limit" end

	local delivery = self.deliveries[entry.kind]

	if not delivery then return false, "core.failed" end

	if delivery.check then
		local ok, problem = delivery.check(ply, entry)
		if ok == false then return false, problem end
	end

	local allowed, reason = Events:Query("CanPlayerBuy", ply, entry)
	if allowed == false then return false, reason or "core.failed" end

	return true
end

function Market:Buy(ply, id)
	local entry = self.entries[id]
	if not entry then return false, "market.unknown", id end
	if not ply:Alive() then return false, "core.must_be_alive" end

	local ok, problem = self:CanBuy(ply, entry)
	if not ok then return false, problem end

	local paid, failure, receipt = Economy:Purchase(ply, self:GetPrice(entry, ply), {
		reason = "market_purchase",
		source = "market",
		actor = ply,
		meta = {entry = id},
	})

	if not paid then return false, failure end

	local result = self.deliveries[entry.kind].deliver(ply, entry)

	if not result then
		Economy:AddMoney(ply, receipt.total, {reason = "refund", source = "market", meta = {entry = id}})

		return false, "market.failed"
	end

	Events:Emit("PlayerPurchased", ply, entry, receipt, result)

	return true, nil, receipt, result
end

function Market:Request(ply, id)
	local ok, problem, receipt = self:Buy(ply, id)

	if not ok then
		Commands:Reply(ply, "error", problem, receipt or id)

		return false
	end

	Commands:Reply(ply, "success", "market.bought", self:GetName(self.entries[id]), Currency:FormatMajor(receipt.total))

	return true
end

MODULE:Receive("market/buy", function(ply, id)
	Market:Request(ply, id)
end)

MODULE:Command("buy", {
	description = "Buy something from the shop by its id.",
	playerOnly = true,
	cooldown = 1,
	args = {{name = "item", type = "string"}},
	run = function(ply, args)
		Market:Request(ply, string.lower(args.item))
	end,
})

MODULE:On("MarketEntryRegistered", "register-entry-command", function(entry)
	if not entry.command then return end

	MODULE:Command(entry.command, {
		description = "market.tab",
		playerOnly = true,
		hidden = true,
		cooldown = 1,
		run = function(ply) Market:Request(ply, entry.id) end,
	})
end)
