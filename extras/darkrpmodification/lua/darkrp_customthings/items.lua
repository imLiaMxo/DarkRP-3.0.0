local Items = DarkRP.Items

local Inventory = DarkRP.Inventory
local Commands = DarkRP.Commands
local FULL_REPAIR = 100

Items:Register("taxi_meter", {
	name = "custom.item_taxi_meter",
	description = "custom.item_taxi_meter_desc",
	model = "models/props_lab/reciever01d.mdl",
	category = "equipment",
	weight = 1,
	stack = 1,
	price = 75,
	restrictions = {jobs = {"taxi"}},
})

Items:Register("toolkit", {
	name = "custom.item_toolkit",
	description = "custom.item_toolkit_desc",
	model = "models/props_c17/tools_wrench01a.mdl",
	category = "equipment",
	weight = 2,
	stack = 3,
	price = 220,
	onUse = function(ply)
		local held = ply:GetActiveWeapon()
		local item = IsValid(held) and held.darkrpItemId and Inventory:GetItem(held.darkrpItemId)

		if not item then
			Commands:Reply(ply, "error", "custom.toolkit_nothing")

			return false
		end

		Inventory:Repair(item, FULL_REPAIR)
		Commands:Reply(ply, "success", "custom.toolkit_used")

		return 1
	end,
})
