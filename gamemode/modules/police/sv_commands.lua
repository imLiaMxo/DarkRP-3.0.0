local MODULE = DarkRP.Modules:Get("police")
local Police = DarkRP.Police

local Commands = DarkRP.Commands
local Economy = DarkRP.Economy
local Notify = DarkRP.Notify
local L = DarkRP.L
local MAX_PERCENT = 100

local function mayorOnly(ply)
	if Police:IsMayor(ply) then return true end

	Commands:Reply(ply, "error", "police.not_mayor")

	return false
end

local function announce(kind, phrase, ...)
	if not Notify then return end

	Notify:Broadcast({type = kind, phrase = phrase, args = {...}})
end

local function reply(ply, ok, problem, phrase, ...)
	if not ok then
		Commands:Reply(ply, "error", problem or "core.failed", ...)

		return
	end

	Commands:Reply(ply, "success", phrase, ...)
end

MODULE:Command("wanted", {
	description = "Mark a player as wanted by the police.",
	playerOnly = true,
	args = {{name = "target", type = "player"}, {name = "reason", type = "text"}},
	run = function(ply, args) Police:RequestWanted(ply, args.target, args.reason) end,
})

MODULE:Command("unwanted", {
	description = "Clear a player's wanted status.",
	playerOnly = true,
	args = {{name = "target", type = "player"}},
	run = function(ply, args) Police:RequestUnwanted(ply, args.target) end,
})

MODULE:Command("warrant", {
	description = "Request a search warrant for a player.",
	playerOnly = true,
	args = {{name = "target", type = "player"}, {name = "reason", type = "text"}},
	run = function(ply, args) Police:RequestWarrantFor(ply, args.target, args.reason) end,
})

MODULE:Command("fine", {
	description = "Fine a nearby player.",
	playerOnly = true,
	args = {{name = "target", type = "player"}, {name = "amount", type = "money"}, {name = "reason", type = "text", optional = true}},
	run = function(ply, args) Police:RequestFine(ply, args.target, args.amount, args.reason) end,
})

MODULE:Command("payfine", {
	description = "Pay the fine you were given.",
	playerOnly = true,
	run = function(ply) Police:RequestPayFine(ply) end,
})

MODULE:Command("unarrest", {
	description = "Release a nearby player from arrest.",
	playerOnly = true,
	args = {{name = "target", type = "player"}},
	run = function(ply, args) Police:RequestRelease(ply, args.target) end,
})

MODULE:Command("addlaw", {
	description = "Pass a new law.",
	playerOnly = true,
	args = {{name = "law", type = "text"}},
	run = function(ply, args)
		if not mayorOnly(ply) then return end

		local ok, problem = Police:AddLaw(args.law, ply)

		if ok then
			announce("info", "police.law_added")
		end

		reply(ply, ok, problem, "police.law_added")
	end,
})

MODULE:Command("removelaw", {
	description = "Repeal a law by its number.",
	playerOnly = true,
	args = {{name = "number", type = "integer", min = 1}},
	run = function(ply, args)
		if not mayorOnly(ply) then return end

		local ok, problem = Police:RemoveLaw(args.number, ply)

		reply(ply, ok, problem, "police.law_removed")
	end,
})

MODULE:Command("resetlaws", {
	description = "Restore the default laws.",
	playerOnly = true,
	run = function(ply)
		if not mayorOnly(ply) then return end

		Police:ResetLaws(ply)
		Commands:Reply(ply, "success", "police.laws_reset")
	end,
})

MODULE:Command("lockdown", {
	description = "Start a city-wide lockdown.",
	playerOnly = true,
	run = function(ply)
		if not mayorOnly(ply) then return end

		local ok, problem, detail = Police:StartLockdown(ply)

		if not ok then
			Commands:Reply(ply, "error", problem, detail)

			return
		end

		announce("warning", "police.lockdown_started")
	end,
})

MODULE:Command("unlockdown", {
	description = "End the lockdown.",
	playerOnly = true,
	run = function(ply)
		if not mayorOnly(ply) then return end

		local ok, problem = Police:EndLockdown(ply)

		if not ok then
			Commands:Reply(ply, "error", problem)

			return
		end

		announce("info", "police.lockdown_ended")
	end,
})

MODULE:Command("tax", {
	description = "Set a tax rate as mayor.",
	playerOnly = true,
	args = {{name = "tax", type = "string"}, {name = "percent", type = "number", min = 0, max = MAX_PERCENT}},
	run = function(ply, args)
		if not mayorOnly(ply) then return end

		local id = string.lower(args.tax)
		local ok, problem, detail = Economy:SetTaxRate(id, args.percent, ply)

		if not ok then
			Commands:Reply(ply, "error", problem, detail or args.tax)

			return
		end

		announce("info", "economy.tax_changed", L(Economy.taxes[id].name), args.percent)
	end,
})

MODULE:Command("addjailpos", {
	description = "Add a jail position where you are standing.",
	permission = "police.manage",
	playerOnly = true,
	audit = true,
	run = function(ply)
		Commands:Reply(ply, "success", "police.jail_added", Police:AddJailPosition(ply:GetPos()))
	end,
})

MODULE:Command("clearjailpos", {
	description = "Remove every jail position on this map.",
	permission = "police.manage",
	audit = true,
	run = function(ply)
		Police:ClearJailPositions()
		Commands:Reply(ply, "success", "police.jail_cleared")
	end,
})

MODULE:On("PlayerArrested", "announce-arrest", function(target)
	announce("info", "police.arrest_broadcast", target:Nick())
end)

MODULE:On("PlayerWarranted", "announce-warrant", function(target, _, reason)
	announce("warning", "police.warrant_issued", target:Nick(), reason)
end)

MODULE:On("PlayerWarrantExpired", "announce-warrant-expiry", function(target)
	announce("info", "police.warrant_expired", target:Nick())
end)

MODULE:On("PlayerUnwanted", "announce-unwanted", function(target, officer)
	if IsValid(officer) then return end

	announce("info", "police.wanted_cleared", target:Nick())
end)
