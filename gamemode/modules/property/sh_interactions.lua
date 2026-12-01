local Property = DarkRP.Property

local KEY_COOLDOWN = 0.5
local BUY_ORDER = 10
local SELL_ORDER = 20
local LOCK_ORDER = 30
local UNLOCK_ORDER = 31
local TITLE_ORDER = 40
local SHARE_ORDER = 50
local UNSHARE_ORDER = 51
local KNOCK_ORDER = 60

local function isOwner(ply, target)
	return Property:IsOwner(ply, target)
end

local function hasKeys(ply, target)
	return Property:HasKeys(ply, target)
end

local function register(interactions)
	interactions:RegisterTargetKind("property", function(entity)
		return Property:IsProperty(entity)
	end)

	interactions:Register("property.buy", {
		label = "property.interact_buy",
		target = "property",
		order = BUY_ORDER,
		filter = function(_, target) return Property:IsForSale(target) end,
		action = function(ply, target) Property:RequestBuy(ply, target) end,
	})

	interactions:Register("property.sell", {
		label = "property.interact_sell",
		target = "property",
		order = SELL_ORDER,
		filter = isOwner,
		action = function(ply, target) Property:RequestSell(ply, target) end,
	})

	interactions:Register("property.lock", {
		label = "property.interact_lock",
		target = "property",
		order = LOCK_ORDER,
		cooldown = KEY_COOLDOWN,
		filter = hasKeys,
		action = function(ply, target) Property:RequestLock(ply, target, true) end,
	})

	interactions:Register("property.unlock", {
		label = "property.interact_unlock",
		target = "property",
		order = UNLOCK_ORDER,
		cooldown = KEY_COOLDOWN,
		filter = hasKeys,
		action = function(ply, target) Property:RequestLock(ply, target, false) end,
	})

	interactions:Register("property.title", {
		label = "property.interact_title",
		target = "property",
		order = TITLE_ORDER,
		filter = isOwner,
		prompt = {type = "text", title = "property.interact_title", label = "property.prompt_title"},
		action = function(ply, target, input) Property:RequestTitle(ply, target, input) end,
	})

	interactions:Register("property.share", {
		label = "property.interact_add",
		target = "property",
		order = SHARE_ORDER,
		filter = isOwner,
		prompt = {type = "text", title = "property.interact_add", label = "property.prompt_player"},
		action = function(ply, target, input) Property:RequestShare(ply, target, input, true) end,
	})

	interactions:Register("property.unshare", {
		label = "property.interact_remove",
		target = "property",
		order = UNSHARE_ORDER,
		filter = isOwner,
		prompt = {type = "text", title = "property.interact_remove", label = "property.prompt_player"},
		action = function(ply, target, input) Property:RequestShare(ply, target, input, false) end,
	})

	interactions:Register("property.knock", {
		label = "property.interact_knock",
		target = "property",
		order = KNOCK_ORDER,
		cooldown = KEY_COOLDOWN,
		filter = function(ply, target) return Property:IsDoor(target) and not hasKeys(ply, target) end,
		action = function(_, target) Property:Knock(target) end,
	})
end

local interactions = DarkRP.Services:Get("Interactions")

if interactions then
	register(interactions)
end
