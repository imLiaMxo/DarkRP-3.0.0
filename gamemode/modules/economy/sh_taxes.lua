local Economy = DarkRP.Economy

local Config = DarkRP.Config
local Net = DarkRP.Net
local PERCENT = 100
local HALF = 0.5

Economy.taxes = Economy.taxes or {}

function Economy:RegisterTax(id, definition)
	definition.id = id
	definition.config = definition.config or ("economy.tax." .. id)
	self.taxes[id] = definition
	Net:Intern(id)
end

function Economy:GetTax(id)
	return self.taxes[id]
end

function Economy:GetTaxRate(id)
	local definition = self.taxes[id]
	if not definition then return 0 end

	return Config:Get(definition.config) or 0
end

function Economy:TaxOn(id, minor)
	return math.floor(minor * self:GetTaxRate(id) / PERCENT + HALF)
end

Economy:RegisterTax("sales", {name = "economy.tax_sales"})
Economy:RegisterTax("income", {name = "economy.tax_income"})
Economy:RegisterTax("property", {name = "economy.tax_property"})
Economy:RegisterTax("transfer", {name = "economy.tax_transfer"})
