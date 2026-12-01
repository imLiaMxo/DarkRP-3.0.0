local MODULE = DarkRP.Modules:Get("economy")

local MAX_DECIMALS = 4
local MAX_PERCENT = 100

local function currency(key, definition)
	definition.replicated = true
	definition.category = "currency"
	MODULE:Config("currency." .. key, definition)
end

local function economy(key, definition)
	definition.category = "economy"
	MODULE:Config("economy." .. key, definition)
end

local function tax(id, default, description)
	economy("tax." .. id, {
		type = "number",
		default = default,
		min = 0,
		max = MAX_PERCENT,
		replicated = true,
		description = description,
	})
end

currency("code", {type = "string", default = "GBP", maxLength = 8, description = "Currency code shown in statements."})
currency("symbol", {type = "string", default = "£", maxLength = 8, description = "Symbol of the main unit."})
currency("symbolAfter", {type = "boolean", default = false, description = "Place the symbol after the amount."})
currency("thousands", {type = "string", default = ",", maxLength = 1, description = "Thousands separator."})
currency("decimalMark", {type = "string", default = ".", maxLength = 1, description = "Separator between the main unit and the sub unit."})
currency("mainName", {type = "string", default = "pounds", maxLength = 24, description = "Name of the main unit."})
currency("subName", {type = "string", default = "pence", maxLength = 24, description = "Name of the sub unit."})

currency("decimals", {
	type = "integer",
	default = 2,
	min = 0,
	max = MAX_DECIMALS,
	restart = true,
	description = "Sub unit digits. Balances are stored in sub units, so only change this on a fresh database.",
})

economy("startingMoney", {type = "money", default = 500, min = 0, description = "Cash given to a player who joins for the first time."})
economy("maxWallet", {type = "money", default = 0, min = 0, replicated = true, description = "Most cash a player may carry. Zero is unlimited."})
economy("autoOpenChecking", {type = "boolean", default = true, description = "Open a current account for every new player."})
economy("salaryDestination", {type = "enum", options = {"wallet", "bank"}, default = "wallet", description = "Where salaries are paid."})
economy("salariesFromTreasury", {type = "boolean", default = false, description = "Pay salaries out of the treasury while it has funds."})
economy("salesToTreasury", {type = "boolean", default = false, description = "Send shop revenue to the treasury instead of removing it from circulation."})
economy("bankAnywhere", {type = "boolean", default = false, replicated = true, description = "Allow banking without standing at a cash machine."})
economy("atmRange", {type = "number", default = 160, min = 32, description = "Distance from a cash machine within which banking is allowed."})
economy("payRange", {type = "number", default = 200, min = 32, replicated = true, description = "Distance within which players can hand each other cash."})
economy("minimumDrop", {type = "money", default = 1, min = 0, description = "Smallest amount of cash that can be dropped."})
economy("maxDroppedMoney", {type = "integer", default = 200, min = 1, description = "Loose cash entities allowed in the world at once."})
economy("maxDroppedPerPlayer", {type = "integer", default = 10, min = 1, description = "Loose cash entities one player may have dropped at once."})
economy("droppedMoneyLifetime", {type = "duration", default = 600, min = 0, description = "Seconds before dropped cash disappears. Zero keeps it until picked up."})
economy("deathDropPercent", {type = "number", default = 0, min = 0, max = MAX_PERCENT, description = "Share of carried cash dropped on death."})
economy("auditThreshold", {type = "money", default = 100000, min = 0, description = "Transactions at or above this amount are written to the audit trail."})
economy("interestInterval", {type = "duration", default = 1800, min = 60, description = "Seconds between interest payments."})
economy("interestRate", {type = "number", default = 0.5, min = 0, max = MAX_PERCENT, replicated = true, description = "Percent paid on savings each interval."})
economy("interestCap", {type = "money", default = 5000, min = 0, description = "Largest single interest payment. Zero is unlimited."})
economy("openingFee", {type = "money", default = 250, min = 0, replicated = true, description = "Fee charged for opening an additional account."})
economy("maxStandingOrders", {type = "integer", default = 5, min = 0, replicated = true, description = "Standing orders a player may have."})
economy("minimumOrderInterval", {type = "duration", default = 300, min = 60, replicated = true, description = "Shortest interval allowed for a standing order."})
economy("orderFailureLimit", {type = "integer", default = 3, min = 1, description = "Failed attempts before a standing order is cancelled."})
economy("mayorTaxLimit", {type = "number", default = 30, min = 0, max = MAX_PERCENT, replicated = true, description = "Highest tax rate that can be set without the economy.manage permission."})
economy("atmModel", {type = "string", default = "models/props_combine/combine_interface001.mdl", description = "Model used by cash machines."})
economy("moneyModel", {type = "string", default = "models/props/cs_assault/money.mdl", description = "Model used by loose cash."})
economy("prices", {type = "map", default = {}, replicated = true, description = "Price overrides keyed by price id."})

tax("sales", 5, "Percent added to shop purchases.")
tax("income", 0, "Percent withheld from salaries.")
tax("property", 0, "Percent of a property's price charged each property tax interval.")
tax("transfer", 0, "Percent charged on bank transfers to other players.")
