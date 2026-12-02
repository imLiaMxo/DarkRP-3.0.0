DarkRP.Config:SetMany({
	["interface.serverName"] = "My DarkRP Server",
	["interface.accent"] = Color(200, 52, 52),
	["core.language"] = "en",

	["currency.code"] = "GBP",
	["currency.symbol"] = "£",
	["currency.symbolAfter"] = false,
	["currency.decimals"] = 2,
	["currency.mainName"] = "pounds",
	["currency.subName"] = "pence",

	["economy.startingMoney"] = 500,
	["economy.salaryDestination"] = "wallet",
	["economy.tax.sales"] = 5,
	["economy.tax.income"] = 0,
	["economy.tax.property"] = 0,
	["economy.tax.transfer"] = 0,
	["economy.interestRate"] = 0.5,
	["economy.mayorTaxLimit"] = 30,
	["economy.prices"] = {
		["property:door"] = 30,
		["property:vehicle"] = 40,
	},

	["jobs.paydayInterval"] = 300,
	["jobs.changeCooldown"] = 60,

	["property.maxDoors"] = 20,
	["property.taxInterval"] = 900,

	["police.arrestTime"] = 120,
	["police.wantedTime"] = 300,

	["chat.range.talk"] = 250,
	["chat.range.whisper"] = 90,
	["chat.range.yell"] = 550,
	["voice.range.talk"] = 550,

	["inventory.maxBags"] = 2,
	["inventory.bagPrice"] = 25000,
	["inventory.sellRate"] = 50,

	["players.customNames"] = true,
	["dpp.propLimit"] = 60,
})
