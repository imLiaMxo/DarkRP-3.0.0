local Business = DarkRP.Business

local SHOP_CLASS = "darkrp_shop"
local BROWSE_ORDER = 10
local APPLY_ORDER = 20
local INFO_ORDER = 30
local STOCK_ORDER = 40
local REMOVE_ORDER = 50
local APPLY_COOLDOWN = 10

local function reply(ply, ok, problem, phrase, ...)
	DarkRP.Commands:Reply(ply, ok and "success" or "error", ok and phrase or (problem or "core.failed"), ...)
end

local function isUnemployed(ply)
	return Business:NameOf(ply) == nil
end

local function register(interactions)
	interactions:Register("business.browse", {
		label = "business.interact_browse",
		classes = {SHOP_CLASS},
		order = BROWSE_ORDER,
		clientAction = function(target) Business:RequestBrowse(target) end,
	})

	interactions:Register("business.info", {
		label = "business.interact_info",
		classes = {SHOP_CLASS},
		order = INFO_ORDER,
		clientAction = function(target) Business:RequestBrowse(target) end,
	})

	interactions:Register("business.apply", {
		label = "business.interact_apply",
		classes = {SHOP_CLASS},
		order = APPLY_ORDER,
		cooldown = APPLY_COOLDOWN,
		filter = isUnemployed,
		action = function(ply, target)
			local business = Business:OfShop(target)
			if not business then return end

			local ok, problem, detail = Business:Apply(ply, business)

			reply(ply, ok, problem, "business.applied", ok and business.name or detail)
		end,
	})

	interactions:Register("business.stock", {
		label = "business.interact_stock",
		classes = {SHOP_CLASS},
		order = STOCK_ORDER,
		filter = function(ply, target) return Business:NameOf(ply) ~= nil and Business:NameOf(ply) == target:GetLabel() end,
		action = function(ply, target)
			local ok, problem = Business:OpenStock(ply, target)

			if not ok then
				reply(ply, false, problem)
			end
		end,
	})

	interactions:Register("business.remove", {
		label = "business.interact_remove",
		classes = {SHOP_CLASS},
		order = REMOVE_ORDER,
		filter = function(ply, target) return Business:NameOf(ply) ~= nil and Business:NameOf(ply) == target:GetLabel() end,
		action = function(ply, target)
			local ok, problem = Business:RemoveShop(ply, target)

			reply(ply, ok, problem, "business.shop_removed")
		end,
	})
end

local interactions = DarkRP.Services:Get("Interactions")

if interactions then
	register(interactions)
end
