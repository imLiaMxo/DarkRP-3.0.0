local MODULE = DarkRP.Modules:Get("lottery")
local Lottery = DarkRP.Lottery

local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local Services = DarkRP.Services
local Votes = DarkRP.Votes
local Util = DarkRP.Util
local VOTE_ID = "lottery"
local FALLBACK_ACCOUNT = "checking"
local PERCENT = 100

Lottery.readyAt = Lottery.readyAt or 0

local function announce(kind, phrase, ...)
	local notify = Services:Get("Notify")

	if notify then
		notify:Broadcast({type = kind, phrase = phrase, args = {...}})

		return
	end

	for _, ply in player.Iterator() do
		Commands:Reply(ply, kind, phrase, ...)
	end
end

local function shuffled(list)
	local copy = {}

	for index, value in ipairs(list) do
		copy[index] = value
	end

	for index = #copy, 2, -1 do
		local other = math.random(index)

		copy[index], copy[other] = copy[other], copy[index]
	end

	return copy
end

local function deposit(ply, amount, reason)
	local options = {reason = reason, source = "lottery"}

	if not IsValid(ply) then return false end
	if Economy:AddMoney(ply, amount, options) then return true end

	options.account = FALLBACK_ACCOUNT

	return Economy:AddMoney(ply, amount, options) == true
end

local function reportLost(ply, amount)
	local steamId = IsValid(ply) and ply:SteamID64() or nil

	MODULE:Error("a lottery ticket of %s could not be returned to %s", Currency:FormatMajor(amount), steamId or "a player who left")
	Events:Emit("Audit", "lottery", "refund_failed", {target = steamId, data = {amount = amount}})
end

function Lottery:IsRunning()
	return self.current ~= nil
end

function Lottery:GetCurrent()
	return self.current
end

function Lottery:MayStart(ply)
	local jobs = Services:Get("Jobs")

	return Permissions:Has(ply, "lottery.start") or (jobs ~= nil and jobs:HasFlag(ply, "mayor"))
end

function Lottery:CanStart(ply, cost)
	local minimum, maximum = Config:Get("lottery.minCost"), Config:Get("lottery.maxCost")
	local wait = self.readyAt - CurTime()

	if not Config:Get("lottery.enabled") then return false, "lottery.disabled" end
	if self.current then return false, "lottery.running" end
	if not self:MayStart(ply) then return false, "lottery.not_mayor" end

	if cost < minimum or cost > maximum then
		return false, "lottery.cost_range", Currency:FormatMajor(minimum), Currency:FormatMajor(maximum)
	end

	if wait > 0 and not Permissions:Has(ply, "lottery.start") then
		return false, "lottery.cooldown", Util.FormatDuration(math.ceil(wait))
	end

	local allowed, reason = Events:Query("CanStartLottery", ply, cost)
	if allowed == false then return false, reason or "lottery.blocked" end

	return true
end

function Lottery:Start(ply, cost)
	local ok, problem, first, second = self:CanStart(ply, cost)
	if not ok then return false, problem, first, second end

	local lottery = {cost = cost, entrants = {}, order = {}, starter = ply}

	local vote, failure = Votes:Start({
		id = VOTE_ID,
		question = "lottery.question",
		args = {Currency:FormatMajor(cost)},
		initiator = ply,
		cancelWithInitiator = false,
		duration = Config:Get("lottery.duration"),
		data = {kind = "lottery"},
		onResult = function(_, _, _, cancelled) self:Finish(lottery, cancelled) end,
	})

	if not vote then return false, failure end

	lottery.vote = vote
	self.current = lottery
	self.readyAt = CurTime() + Config:Get("lottery.cooldown")
	announce("info", "lottery.started", ply:Nick(), Currency:FormatMajor(cost))
	Events:Emit("LotteryStarted", ply, cost)
	Events:Emit("Audit", "lottery", "started", {actor = ply, data = {cost = cost}})

	return true
end

function Lottery:Enter(ply)
	local lottery = self.current

	if not lottery or lottery.entrants[ply] then return false end

	local paid, problem = Economy:TakeMoney(ply, lottery.cost, {reason = "lottery_ticket", source = "lottery", actor = ply})

	if not paid then
		Commands:Reply(ply, "error", problem or "economy.insufficient_funds")

		return false
	end

	lottery.entrants[ply] = true
	lottery.order[#lottery.order + 1] = ply
	Commands:Reply(ply, "success", "lottery.entered", Currency:FormatMajor(lottery.cost))
	Events:Emit("PlayerEnteredLottery", ply, lottery.cost)

	return true
end

function Lottery:Withdraw(ply)
	local lottery = self.current

	if not lottery or not lottery.entrants[ply] then return false end

	lottery.entrants[ply] = nil
	table.RemoveByValue(lottery.order, ply)

	if not deposit(ply, lottery.cost, "lottery_refund") then
		reportLost(ply, lottery.cost)
	end

	Events:Emit("PlayerLeftLottery", ply, lottery.cost)

	return true
end

function Lottery:Refund(lottery)
	for _, ply in ipairs(lottery.order) do
		if not deposit(ply, lottery.cost, "lottery_refund") then
			reportLost(ply, lottery.cost)
		end
	end

	announce("warning", "lottery.cancelled")
	Events:Emit("LotteryCancelled", lottery)
end

function Lottery:PayWinner(lottery, prize)
	for _, ply in ipairs(shuffled(lottery.order)) do
		if deposit(ply, prize, "lottery_win") then return ply end
	end

	return nil
end

function Lottery:Award(lottery)
	local pot = Currency:ToMinor(lottery.cost) * #lottery.order
	local treasury = Economy:GetSystemAccount()
	local cut = treasury and math.floor(pot * Config:Get("lottery.treasuryCut") / PERCENT) or 0
	local prize = Currency:ToMajor(pot - cut)
	local winner = self:PayWinner(lottery, prize)

	if not winner then return false end

	if cut > 0 then
		Economy:Post({to = treasury, amount = cut, reason = "lottery_cut", source = "lottery"})
	end

	announce("success", "lottery.won", winner:Nick(), Currency:FormatMajor(prize))
	Events:Emit("LotteryFinished", winner, prize, lottery)
	Events:Emit("Audit", "lottery", "won", {actor = winner, data = {prize = prize, tickets = #lottery.order}})

	return true
end

function Lottery:Finish(lottery, cancelled)
	if self.current ~= lottery then return end

	self.current = nil

	if cancelled then
		self:Refund(lottery)

		return
	end

	if #lottery.order == 0 then
		announce("info", "lottery.nobody")
		Events:Emit("LotteryFinished", nil, 0, lottery)

		return
	end

	if not self:Award(lottery) then
		self:Refund(lottery)
	end
end

MODULE:On("PlayerDataUnloading", "return-ticket-on-leave", function(ply)
	Lottery:Withdraw(ply)
end)

MODULE:On("VoteCast", "buy-lottery-ticket", function(vote, ply, answer)
	local lottery = Lottery.current

	if lottery and lottery.vote == vote and answer then
		Lottery:Enter(ply)
	end
end)

MODULE:Command("lottery", {
	description = "Start a lottery. Everyone is asked whether they want a ticket at the price you set.",
	playerOnly = true,
	cooldown = 2,
	args = {{name = "cost", type = "money", optional = true}},
	run = function(ply, args)
		local ok, problem, first, second = Lottery:Start(ply, args.cost or Config:Get("lottery.minCost"))

		if not ok then
			Commands:Reply(ply, "error", problem, first, second)
		end
	end,
})
