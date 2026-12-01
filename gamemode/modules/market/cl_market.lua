local Market = DarkRP.Market

local Net = DarkRP.Net

function Market:RequestBuy(id)
	return Net:SendToServer("market/buy", id)
end
