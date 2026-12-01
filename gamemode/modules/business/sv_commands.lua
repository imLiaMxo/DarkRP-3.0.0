local MODULE = DarkRP.Modules:Get("business")
local Business = DarkRP.Business

local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local CLEAR_WORDS = {none = true, clear = true, remove = true, off = true}

local ACTIONS = {}

local function fail(ply, problem, ...)
	Commands:Reply(ply, "error", problem or "core.failed", ...)
end

local function own(ply)
	local business = Business:Of(ply)

	if not business then
		fail(ply, "business.none")
	end

	return business
end

local function findStaff(ply, business, text)
	local target = Util.FindPlayer(text or "")

	if not target then
		fail(ply, "core.player_not_found", text or "")

		return nil
	end

	return target, business.staff[target:SteamID64()]
end

function ACTIONS.create(ply, rest)
	Business:Create(ply, rest, function(ok, problem, business)
		if not ok then
			fail(ply, problem)

			return
		end

		Commands:Reply(ply, "success", "business.created", business.name)
	end)
end

function ACTIONS.close(ply)
	local business = own(ply)
	if not business then return end

	if not Business:IsOwner(ply, business) then
		fail(ply, "business.not_owner")

		return
	end

	local ok, problem = Business:Close(business, ply)

	if not ok then
		fail(ply, problem)

		return
	end

	Commands:Reply(ply, "success", "business.closed", business.name)
end

function ACTIONS.info(ply)
	local business = own(ply)
	if not business then return end

	local account = Business:Account(business)
	local owner = PlayerData:GetOnline(business.owner)

	Commands:Reply(
		ply,
		"info",
		"business.info",
		business.name,
		owner and owner:Nick() or business.owner,
		table.Count(business.staff),
		Currency:Format(account and account.balance or 0),
		account and Economy:AccountNumber(account.id) or ""
	)
end

function ACTIONS.hire(ply, rest)
	local business = own(ply)
	local target = business and findStaff(ply, business, rest)
	if not target then return end

	local ok, problem, detail = Business:Hire(business, ply, target)

	if not ok then
		fail(ply, problem, detail)

		return
	end

	Commands:Reply(ply, "success", "business.hired", target:Nick(), business.name)
	Commands:Reply(target, "success", "business.you_hired", business.name)
end

function ACTIONS.fire(ply, rest)
	local business = own(ply)
	local target = business and findStaff(ply, business, rest)
	if not target then return end

	local ok, problem = Business:Fire(business, ply, target:SteamID64())

	if not ok then
		fail(ply, problem)

		return
	end

	Commands:Reply(ply, "success", "business.fired", target:Nick(), business.name)
	Commands:Reply(target, "warning", "business.you_fired", business.name)
end

function ACTIONS.leave(ply)
	local business = own(ply)
	if not business then return end

	local ok, problem = Business:Fire(business, ply, ply:SteamID64())

	if not ok then
		fail(ply, problem)

		return
	end

	Commands:Reply(ply, "info", "business.you_fired", business.name)
end

function ACTIONS.wage(ply, rest)
	local business = own(ply)
	local name, amount = string.match(rest, "^(%S+)%s+(%S+)$")
	local target = business and findStaff(ply, business, name)
	if not target then return end

	local minor = Currency:Parse(amount or "")
	local ok, problem, detail = Business:SetWage(business, ply, target:SteamID64(), minor and Currency:ToMajor(minor))

	if not ok then
		fail(ply, problem, detail)

		return
	end

	Commands:Reply(ply, "success", "business.wage_set", target:Nick(), Currency:Format(minor))
end

function ACTIONS.role(ply, rest)
	local business = own(ply)
	local name, role = string.match(rest, "^(%S+)%s+(%S+)$")
	local target = business and findStaff(ply, business, name)
	if not target then return end

	local ok, problem = Business:SetRole(business, ply, target:SteamID64(), string.lower(role or ""))

	if not ok then
		fail(ply, problem)

		return
	end

	Commands:Reply(ply, "success", "business.role_set", target:Nick(), string.lower(role))
end

local function moveFunds(method, phrase)
	return function(ply, rest)
		local business = own(ply)
		if not business then return end

		local minor = Currency:Parse(rest)

		if not minor or not Currency:IsValidAmount(minor) then
			fail(ply, "economy.invalid_amount")

			return
		end

		local ok, problem = Business[method](Business, ply, business, Currency:ToMajor(minor))

		if not ok then
			fail(ply, problem)

			return
		end

		Commands:Reply(ply, "success", phrase, Currency:Format(minor))
	end
end

ACTIONS.deposit = moveFunds("Deposit", "business.deposited")
ACTIONS.withdraw = moveFunds("Withdraw", "business.withdrew")

function ACTIONS.price(ply, rest)
	local business = own(ply)
	local itemId, amount = string.match(rest, "^(%S+)%s+(%S+)$")
	if not business then return end

	local clearing = CLEAR_WORDS[string.lower(amount or "")]
	local minor = not clearing and Currency:Parse(amount or "") or nil

	if not itemId or (not clearing and not minor) then
		fail(ply, "economy.invalid_amount")

		return
	end

	local ok, phrase, first, second = Business:SetPrice(business, ply, string.lower(itemId), minor and Currency:ToMajor(minor))

	if not ok then
		fail(ply, phrase, first, second)

		return
	end

	local items = DarkRP.Services:Get("Items")

	Commands:Reply(ply, "success", phrase, items:GetName(string.lower(itemId)), first)
end

function ACTIONS.placeshop(ply)
	local business = own(ply)
	if not business then return end

	local ok, problem = Business:PlaceShop(ply, business)

	if not ok then
		fail(ply, problem)

		return
	end

	Commands:Reply(ply, "success", "business.shop_placed")
end

MODULE:Command("business", {
	aliases = {"biz"},
	description = "Manage your business: create, info, hire, fire, leave, wage, role, deposit, withdraw, price, placeshop, close.",
	playerOnly = true,
	cooldown = 1,
	args = {{name = "action", type = "string"}, {name = "rest", type = "text", optional = true}},
	run = function(ply, args)
		local action = ACTIONS[string.lower(args.action)]

		if not action then
			fail(ply, "commands.invalid_argument", "action")

			return
		end

		action(ply, args.rest or "")
	end,
})
