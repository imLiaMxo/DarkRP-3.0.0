local MODULE = DarkRP.Modules:Get("economy")
local Economy = DarkRP.Economy

local Events = DarkRP.Events
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local Util = DarkRP.Util
local PlayerData = DarkRP.PlayerData
local L = DarkRP.L
local MAX_PERCENT = 100

MODULE:Permission("economy.tax", {
	description = "Change tax rates up to the configured limit.",
	default = "superadmin",
})

Commands:RegisterType("money", function(_, text)
	local minor = Currency:Parse(text)
	if not minor or not Currency:IsValidAmount(minor) then return nil, "economy.invalid_amount" end

	return Currency:ToMajor(minor)
end)

local function format(amount)
	return Currency:FormatMajor(amount)
end

local function announcePayment(sender, receiver, amount)
	Commands:Reply(sender, "success", "economy.paid", format(amount), receiver:Nick())
	Commands:Reply(receiver, "success", "economy.received_from", sender:Nick(), format(amount))
end

local function payWithinRange(sender, receiver, amount)
	local range = Config:Get("economy.payRange")

	if sender:GetPos():DistToSqr(receiver:GetPos()) > range * range then
		Commands:Reply(sender, "error", "economy.too_far")

		return
	end

	local ok, problem = Economy:Pay(sender, receiver, amount)

	if not ok then
		Commands:Reply(sender, "error", problem)

		return
	end

	announcePayment(sender, receiver, amount)
end

Economy.PayWithinRange = payWithinRange

MODULE:Command("dropmoney", {
	aliases = {"moneydrop"},
	description = "Drop cash on the ground.",
	playerOnly = true,
	cooldown = 1,
	args = {{name = "amount", type = "money"}},
	run = function(ply, args)
		local ok, problem, detail = Economy:DropMoney(ply, args.amount)

		if not ok then
			Commands:Reply(ply, "error", problem, detail)

			return
		end

		Commands:Reply(ply, "info", "economy.dropped", format(args.amount))
	end,
})

MODULE:Command("give", {
	description = "Hand cash to the player you are looking at.",
	playerOnly = true,
	cooldown = 1,
	args = {{name = "amount", type = "money"}},
	run = function(ply, args)
		local target = Util.EyeTrace(ply, Config:Get("economy.payRange")).Entity

		if not IsValid(target) or not target:IsPlayer() then
			Commands:Reply(ply, "error", "core.invalid_target")

			return
		end

		payWithinRange(ply, target, args.amount)
	end,
})

MODULE:Command("pay", {
	description = "Hand cash to a nearby player by name.",
	playerOnly = true,
	cooldown = 1,
	args = {{name = "target", type = "player"}, {name = "amount", type = "money"}},
	run = function(ply, args)
		payWithinRange(ply, args.target, args.amount)
	end,
})

MODULE:Command("balance", {
	description = "List your accounts and balances.",
	playerOnly = true,
	run = function(ply)
		for _, account in ipairs(Economy:GetAccounts(ply)) do
			local kind = Economy.accountTypes[account.type]
			local number = Economy:AccountNumber(account.id)

			Commands:Reply(ply, "info", "economy.balance_line", account.name, number, L(kind.name), Currency:Format(account.balance))
		end
	end,
})

local function adminCommand(name, description, apply, phrase)
	MODULE:Command(name, {
		description = description,
		permission = "economy.manage",
		audit = true,
		args = {{name = "target", type = "player"}, {name = "amount", type = "money"}},
		run = function(actor, args)
			if not PlayerData:IsLoaded(args.target) then
				Commands:Reply(actor, "error", "economy.target_not_ready")

				return
			end

			local ok, problem = apply(args.target, args.amount, {reason = "admin", source = "admin", actor = actor})

			if not ok then
				Commands:Reply(actor, "error", problem)

				return
			end

			Events:Emit("Audit", "economy", name, {actor = actor, target = args.target, data = {amount = args.amount}})
			Commands:Reply(actor, "success", phrase, args.target:Nick(), format(args.amount))
		end,
	})
end

adminCommand("setmoney", "Set the cash a player is carrying.", function(target, amount, options)
	return Economy:SetMoney(target, amount, options)
end, "economy.admin_set")

adminCommand("addmoney", "Give cash to a player.", function(target, amount, options)
	return Economy:AddMoney(target, amount, options)
end, "economy.admin_added")

adminCommand("takemoney", "Remove cash from a player.", function(target, amount, options)
	return Economy:TakeMoney(target, amount, options)
end, "economy.admin_taken")

MODULE:Command("settax", {
	description = "Change a tax rate.",
	permission = "economy.tax",
	audit = true,
	args = {{name = "tax", type = "string"}, {name = "percent", type = "number", min = 0, max = MAX_PERCENT}},
	run = function(actor, args)
		local id = string.lower(args.tax)
		local ok, problem, detail = Economy:SetTaxRate(id, args.percent, actor)

		if not ok then
			Commands:Reply(actor, "error", problem, detail or args.tax)

			return
		end

		Commands:Reply(actor, "success", "economy.tax_changed", L(Economy.taxes[id].name), args.percent)
	end,
})

MODULE:On("PlayerEarnedMoney", "toast-income", function(ply, _, entry)
	local notify = DarkRP.Services:Get("Notify")
	if not notify or not PlayerData:IsReady(ply) then return end

	local phrase = "economy.reason." .. entry.reason

	notify:Money(ply, entry.amount, DarkRP.Lang:Has(phrase) and phrase or "economy.reason.other")
end)
