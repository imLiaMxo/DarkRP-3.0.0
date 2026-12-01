local MODULE = DarkRP.Modules:Get("property")
local Property = DarkRP.Property

local Commands = DarkRP.Commands
local Currency = DarkRP.Currency
local L = DarkRP.L
local NO_GROUP = "none"
local RESET_PRICE = "reset"

local function lookedAt(ply)
	local entity = Property:LookedAt(ply)

	if not entity then
		Commands:Reply(ply, "error", "property.look_at")
	end

	return entity
end

local function doorCommand(name, definition, run)
	definition.playerOnly = true
	definition.run = function(ply, args)
		local entity = lookedAt(ply)
		if not entity then return end

		run(ply, entity, args)
	end

	MODULE:Command(name, definition)
end

doorCommand("buydoor", {description = "Buy the door or vehicle you are looking at."}, function(ply, entity)
	Property:RequestBuy(ply, entity)
end)

doorCommand("selldoor", {description = "Sell the door or vehicle you are looking at."}, function(ply, entity)
	Property:RequestSell(ply, entity)
end)

doorCommand("doortitle", {
	aliases = {"title"},
	description = "Set the title of a property you own.",
	args = {{name = "title", type = "text", optional = true}},
}, function(ply, entity, args)
	Property:RequestTitle(ply, entity, args.title or "")
end)

doorCommand("addowner", {
	description = "Give another player keys to a property you own.",
	args = {{name = "player", type = "string"}},
}, function(ply, entity, args)
	Property:RequestShare(ply, entity, args.player, true)
end)

doorCommand("removeowner", {
	description = "Take back keys you gave to another player.",
	args = {{name = "player", type = "string"}},
}, function(ply, entity, args)
	Property:RequestShare(ply, entity, args.player, false)
end)

MODULE:Command("sellalldoors", {
	aliases = {"unownalldoors"},
	description = "Sell every property you own.",
	playerOnly = true,
	run = function(ply)
		local count, total = Property:SellAll(ply)

		Commands:Reply(ply, "success", "property.sold_all", count, Currency:Format(total))
	end,
})

doorCommand("doorownable", {
	description = "Toggle whether the door you are looking at can be owned.",
	permission = "property.manage",
	audit = true,
}, function(ply, entity)
	local unownable = not Property:IsUnownable(entity)

	Property:SetUnownable(entity, unownable, ply)
	Commands:Reply(ply, "success", unownable and "property.ownable_off" or "property.ownable_on")
end)

doorCommand("doorgroup", {
	description = "Assign the door you are looking at to a door group, or none.",
	permission = "property.manage",
	audit = true,
	args = {{name = "group", type = "string"}},
}, function(ply, entity, args)
	local groupId = string.lower(args.group)

	if groupId == NO_GROUP then
		Property:SetGroup(entity, nil, ply)
		Commands:Reply(ply, "success", "property.group_cleared")

		return
	end

	local ok, problem, detail = Property:SetGroup(entity, groupId, ply)

	if not ok then
		Commands:Reply(ply, "error", problem, detail)

		return
	end

	Commands:Reply(ply, "success", "property.group_set", L(Property.groups[groupId].name))
end)

doorCommand("doorprice", {
	description = "Override the price of the door you are looking at, or reset it.",
	permission = "property.manage",
	audit = true,
	args = {{name = "price", type = "string"}},
}, function(ply, entity, args)
	if string.lower(args.price) == RESET_PRICE then
		Property:SetPriceOverride(entity, nil, ply)
		Commands:Reply(ply, "success", "property.price_reset")

		return
	end

	local minor = Currency:Parse(args.price)

	if not minor or minor < 0 then
		Commands:Reply(ply, "error", "economy.invalid_amount")

		return
	end

	Property:SetPriceOverride(entity, Currency:ToMajor(minor), ply)
	Commands:Reply(ply, "success", "property.price_set", Currency:Format(minor))
end)

doorCommand("forcesell", {
	description = "Release the property you are looking at from its owner.",
	permission = "property.manage",
	audit = true,
}, function(ply, entity)
	Property:Release(entity)
	Commands:Reply(ply, "success", "property.forced")
end)
