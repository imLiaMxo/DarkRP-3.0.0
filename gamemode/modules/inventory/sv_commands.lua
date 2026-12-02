local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local Commands = DarkRP.Commands
local Events = DarkRP.Events
local Net = DarkRP.Net
local Items = DarkRP.Items
local PlayerData = DarkRP.PlayerData

local function targetInventory(actor, target)
	local inventory = PlayerData:IsLoaded(target) and Inventory:GetPlayerInventory(target)

	if not inventory then
		Commands:Reply(actor, "error", "inventory.target_not_ready")
	end

	return inventory
end

local function audit(action, actor, target, data)
	Events:Emit("Audit", "inventory", action, {actor = actor, target = target, data = data})
end

MODULE:Command("inventory", {
	aliases = {"inv"},
	description = "Open your inventory.",
	playerOnly = true,
	run = function(ply)
		Net:Send("inventory/show", ply)
	end,
})

MODULE:Command("holster", {
	aliases = {"invholster", "storeweapon"},
	description = "Put the weapon you are holding away in your inventory.",
	playerOnly = true,
	cooldown = 0.5,
	run = function(ply)
		Inventory:StoreByClass(ply, "")
	end,
})

MODULE:Command("giveitem", {
	description = "Give an item to a player.",
	permission = "inventory.manage",
	audit = true,
	args = {
		{name = "target", type = "player"},
		{name = "item", type = "string"},
		{name = "amount", type = "integer", optional = true, min = 1},
	},
	run = function(actor, args)
		local inventory = targetInventory(actor, args.target)
		if not inventory then return end

		local amount = args.amount or 1
		local ok, problem, detail = Inventory:Give(inventory, args.item, amount, {force = true, reason = "admin"})

		if not ok then
			Commands:Reply(actor, "error", problem, detail)

			return
		end

		audit("admin_give", actor, args.target, {item = args.item, amount = amount})
		Commands:Reply(actor, "success", "inventory.admin_gave", Items:GetName(args.item), amount, args.target:Nick())
	end,
})

MODULE:Command("takeitem", {
	description = "Take an item from a player.",
	permission = "inventory.manage",
	audit = true,
	args = {
		{name = "target", type = "player"},
		{name = "item", type = "string"},
		{name = "amount", type = "integer", optional = true, min = 1},
	},
	run = function(actor, args)
		local inventory = targetInventory(actor, args.target)
		if not inventory then return end

		local amount = args.amount or 1
		local ok, problem = Inventory:Take(inventory, args.item, amount, {reason = "admin"})

		if not ok then
			Commands:Reply(actor, "error", problem)

			return
		end

		audit("admin_take", actor, args.target, {item = args.item, amount = amount})
		Commands:Reply(actor, "success", "inventory.admin_took", Items:GetName(args.item), amount, args.target:Nick())
	end,
})

MODULE:Command("clearinventory", {
	description = "Destroy everything a player is carrying.",
	permission = "inventory.manage",
	audit = true,
	args = {{name = "target", type = "player"}},
	run = function(actor, args)
		local inventory = targetInventory(actor, args.target)
		if not inventory then return end

		local removed = Inventory:ClearWaiting(inventory)

		for _, item in ipairs(Inventory:ItemList(inventory)) do
			removed = removed + item.amount
			Inventory:Destroy(item)
		end

		for _, item in ipairs(Inventory:HeldItems(args.target)) do
			removed = removed + item.amount
			Inventory:LoseHeld(item)
		end

		audit("admin_clear", actor, args.target, {removed = removed})
		Commands:Reply(actor, "success", "inventory.admin_cleared", args.target:Nick(), removed)
	end,
})
