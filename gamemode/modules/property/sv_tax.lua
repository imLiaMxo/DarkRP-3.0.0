local MODULE = DarkRP.Modules:Get("property")
local Property = DarkRP.Property

local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands

function Property:ValueOf(owned)
	local value = 0

	for _, entity in ipairs(owned) do
		value = value + (self:GetRecord(entity).paid or 0)
	end

	return value
end

function Property:Foreclose(ply, owned)
	for _, entity in ipairs(owned) do
		self:Release(entity)
	end

	Commands:Reply(ply, "warning", "property.foreclosed")
	Events:Emit("PlayerForeclosed", ply, #owned)
end

function Property:TaxPlayer(ply)
	local owned = self:OwnedBy(ply)
	local tax = Economy:TaxOn("property", self:ValueOf(owned))

	if #owned == 0 or tax <= 0 then return end

	local ok, problem = Economy:Post({
		from = Economy:GetWallet(ply),
		to = Economy:GetSystemAccount(),
		amount = tax,
		reason = "property_tax",
		source = "property",
		actor = ply,
	})

	if not ok and problem == "economy.insufficient_funds" then
		self:Foreclose(ply, owned)
	end

	if not ok then return end

	Commands:Reply(ply, "info", "property.tax_paid", Currency:Format(tax))
	Events:Emit("PlayerPaidPropertyTax", ply, Currency:ToMajor(tax))
end

function Property:CollectTax()
	for _, ply in player.Iterator() do
		self:TaxPlayer(ply)
	end
end

Config:Bind("property.taxInterval", "property/tax-interval", function(interval)
	MODULE:RemoveTimer("collect-tax")

	if interval <= 0 then return end

	MODULE:Timer("collect-tax", interval, 0, function() Property:CollectTax() end)
end)
