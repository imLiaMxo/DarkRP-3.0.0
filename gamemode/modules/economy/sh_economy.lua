local MODULE = DarkRP.Modules:Get("economy")
local Economy = MODULE:Service("Economy")

local Currency = DarkRP.Currency
local Net = DarkRP.Net
local Vars = DarkRP.Vars
local ACCOUNT_BASE = 36
local ACCOUNT_DIGITS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local ACCOUNT_PATTERN = "^[0-9A-Z]+$"
local ACCOUNT_NUMBER_LENGTH = 16

Economy.accountTypes = Economy.accountTypes or {}
Economy.ACCOUNT_NUMBER_LENGTH = ACCOUNT_NUMBER_LENGTH

MODULE:Var("money", {codec = Net.Money, private = true, default = 0})

MODULE:Permission("economy.manage", {
	description = "Set balances, tax rates and freeze accounts.",
	default = "superadmin",
})

MODULE:Permission("economy.inspect", {
	description = "View the accounts and transactions of other players.",
	default = "admin",
})

function Economy:RegisterAccountType(id, definition)
	definition.id = id
	self.accountTypes[id] = definition
	Net:Intern(id)
end

function Economy:GetAccountType(id)
	return self.accountTypes[id]
end

function Economy:AccountNumber(id)
	local remaining = id
	local digits = {}

	repeat
		local digit = remaining % ACCOUNT_BASE

		table.insert(digits, 1, string.sub(ACCOUNT_DIGITS, digit + 1, digit + 1))
		remaining = (remaining - digit) / ACCOUNT_BASE
	until remaining == 0

	return table.concat(digits)
end

function Economy:ParseAccountNumber(text)
	local cleaned = string.upper(string.Trim(text))

	if cleaned == "" or #cleaned > ACCOUNT_NUMBER_LENGTH or not string.match(cleaned, ACCOUNT_PATTERN) then return nil end

	local id = 0

	for i = 1, #cleaned do
		id = id * ACCOUNT_BASE + string.find(ACCOUNT_DIGITS, string.sub(cleaned, i, i), 1, true) - 1
	end

	if id > Currency.MAX_MINOR * ACCOUNT_BASE then return nil end

	return id
end

function Economy:GetMoneyMinor(ply)
	return Vars:Get(ply, "money") or 0
end

function Economy:GetMoney(ply)
	return Currency:ToMajor(self:GetMoneyMinor(ply))
end

function Economy:CanAfford(ply, amount)
	local minor = Currency:ToMinor(amount)

	return minor ~= nil and minor >= 0 and self:GetMoneyMinor(ply) >= minor
end

Economy:RegisterAccountType("wallet", {
	name = "economy.type_wallet",
	cash = true,
	maxPerOwner = 1,
})

Economy:RegisterAccountType("checking", {
	name = "economy.type_checking",
	playerOpenable = true,
	transferable = true,
	maxPerOwner = 2,
})

Economy:RegisterAccountType("savings", {
	name = "economy.type_savings",
	playerOpenable = true,
	transferable = true,
	interest = true,
	maxPerOwner = 1,
})

Economy:RegisterAccountType("business", {
	name = "economy.type_business",
	transferable = true,
})

Economy:RegisterAccountType("treasury", {
	name = "economy.type_treasury",
	transferable = true,
})
