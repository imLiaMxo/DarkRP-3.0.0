local MODULE = DarkRP.Modules:Get("business")
local Business = DarkRP.Business

local Net = DarkRP.Net
local Events = DarkRP.Events

function Business:RequestBrowse(shop)
	return Net:SendToServer("business/browse", shop)
end

function Business:RequestBuy(shop, itemId)
	return Net:SendToServer("business/buy", shop, itemId)
end

MODULE:Receive("business/shop", function(index, name, description, owner, staff, isStaff, listings)
	Events:Emit("BusinessShopReceived", {
		shop = Entity(index),
		name = name,
		description = description,
		owner = owner,
		staff = staff,
		isStaff = isStaff,
		listings = listings,
	})
end)
