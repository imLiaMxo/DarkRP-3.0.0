local MODULE = DarkRP.Modules:Get("business")
local Business = MODULE:Service("Business")

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local NAME_LENGTH = 32
local DESCRIPTION_LENGTH = 160
local ITEM_LENGTH = 64
local MAX_LISTINGS = 63
local MAX_STAFF = 31
local AMOUNT_BITS = 16
local COUNT_BITS = 8
local BROWSE_COOLDOWN = 0.5
local BUY_BURST = 4
local BUY_REFILL = 1

Business.NAME_LENGTH = NAME_LENGTH
Business.DESCRIPTION_LENGTH = DESCRIPTION_LENGTH
Business.MAX_AMOUNT = 2 ^ AMOUNT_BITS - 1
Business.ROLES = {employee = true, manager = true}

local function setting(key, definition)
	definition.category = "business"
	MODULE:Config("business." .. key, definition)
end

setting("registrationFee", {type = "money", default = 2500, min = 0, replicated = true, description = "Cost of registering a business."})
setting("shopFee", {type = "money", default = 500, min = 0, replicated = true, description = "Cost of placing a shop counter."})
setting("maxShops", {type = "integer", default = 2, min = 0, replicated = true, description = "Shop counters a business may place."})
setting("maxStaff", {type = "integer", default = 8, min = 0, max = MAX_STAFF, replicated = true, description = "Staff a business may employ."})
setting("maxWage", {type = "money", default = 500, min = 0, replicated = true, description = "Highest wage a business may pay each payday."})
setting("wageInterval", {type = "duration", default = 600, min = 60, description = "Seconds between wage payments when the jobs module is not loaded."})
setting("minPriceRatio", {type = "number", default = 0.25, min = 0, description = "Lowest price a shop may charge, as a share of the item's base price."})
setting("maxPriceRatio", {type = "number", default = 5, min = 1, description = "Highest price a shop may charge, as a multiple of the item's base price."})
setting("shopRange", {type = "number", default = 140, min = 32, replicated = true, description = "Distance within which a shop counter can be used."})
setting("stockSlots", {type = "integer", default = 40, min = 1, description = "Slots in a business stock room."})
setting("stockWeight", {type = "number", default = 400, min = 1, description = "Weight a business stock room can hold."})
setting("shopModel", {type = "string", default = "models/props_c17/display_cooler01a.mdl", description = "Model used by shop counters."})

MODULE:Var("business", {codec = Net.String(NAME_LENGTH)})

MODULE:Permission("business.manage", {
	description = "Close any business and inspect its staff and finances.",
	default = "admin",
})

local Listing = Net.Struct({
	{"item", Net.String(ITEM_LENGTH)},
	{"amount", Net.UInt(AMOUNT_BITS)},
	{"price", Net.Money},
})

Net:Define("business/shop", {
	fields = {
		Net.EntityIndex,
		Net.String(NAME_LENGTH),
		Net.String(DESCRIPTION_LENGTH),
		Net.String(NAME_LENGTH),
		Net.UInt(COUNT_BITS),
		Net.Bool,
		Net.Array(Listing, MAX_LISTINGS),
	},
})

Net:Define("business/browse", {to = "server", fields = {Net.Entity}, cooldown = BROWSE_COOLDOWN})

Net:Define("business/buy", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Entity, Net.String(ITEM_LENGTH)},
	burst = BUY_BURST,
	refill = BUY_REFILL,
})

function Business:NameOf(ply)
	return Vars:Get(ply, "business")
end

local inventory = DarkRP.Services:Get("Inventory")

if inventory then
	inventory:RegisterType("shop", {
		name = "business.stock",
		slotsConfig = "business.stockSlots",
		weightConfig = "business.stockWeight",
	})
end
