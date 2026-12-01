local MODULE = DarkRP.Modules:Get("trading")
local Trading = DarkRP.Trading

local Net = DarkRP.Net
local Events = DarkRP.Events
local Currency = DarkRP.Currency

function Trading:GetState()
	return self.state
end

function Trading:IsOffered(slot)
	local state = self.state
	if not state then return nil end

	for _, line in ipairs(state.own.lines) do
		if line.slot == slot then return line.amount end
	end
end

function Trading:RequestItem(slot, amount)
	return Net:SendToServer("trading/offer-item", slot, amount)
end

function Trading:RequestMoney(amount)
	return Net:SendToServer("trading/offer-money", Currency:ToMinor(amount) or 0)
end

function Trading:RequestReady(ready)
	return Net:SendToServer("trading/ready", ready)
end

function Trading:RequestConfirm()
	return Net:SendToServer("trading/confirm")
end

function Trading:RequestCancel()
	return Net:SendToServer("trading/cancel")
end

function Trading:Answer(requester, accept)
	return Net:SendToServer("trading/respond", requester, accept)
end

MODULE:Receive("trading/request", function(index)
	Events:Emit("TradeRequested", Entity(index))
end)

MODULE:Receive("trading/state", function(partnerIndex, own, theirs)
	local opened = Trading.state == nil

	Trading.state = {partner = Entity(partnerIndex), own = own, theirs = theirs}
	Events:Emit(opened and "TradeOpened" or "TradeStateChanged", Trading.state)
end)

MODULE:Receive("trading/end", function(completed)
	Trading.state = nil
	Events:Emit("TradeEnded", completed)
end)
