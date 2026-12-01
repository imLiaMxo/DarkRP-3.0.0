local MODULE = DarkRP.Modules:Get("hitman")
local Hitman = DarkRP.Hitman

local Vars = DarkRP.Vars
local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local Lang = DarkRP.Lang
local Util = DarkRP.Util
local VOTE_PREFIX = "hitman/"
local TIMER_PREFIX = "contract-"
local REASON_PREFIX = "hitman.reason."
local ACCEPT_RATIO = 0.5
local OFFER_COOLDOWN = 15

Hitman.contracts = Hitman.contracts or {}
Hitman.pending = Hitman.pending or {}
Hitman.customerReady = Hitman.customerReady or {}
Hitman.targetReady = Hitman.targetReady or {}
Hitman.offerCooldown = Hitman.offerCooldown or Util.Cooldown(OFFER_COOLDOWN)

local function remaining(readyAt)
	return Util.FormatDuration(math.ceil(readyAt - CurTime()))
end

local function isArrested(ply)
	local police = DarkRP.Services:Get("Police")

	return police ~= nil and police:IsArrested(ply) == true
end

function Hitman:GetContract(hitman)
	return self.contracts[hitman:SteamID64()]
end

function Hitman:IsBusy(hitman)
	local id = hitman:SteamID64()

	return self.contracts[id] ~= nil or self.pending[id] ~= nil
end

function Hitman:SetPrice(ply, amount)
	local minimum, maximum = Config:Get("hitman.minPrice"), Config:Get("hitman.maxPrice")

	if not self:IsHitman(ply) then return false, "hitman.not_hitman" end

	if amount < minimum or amount > maximum then
		return false, "hitman.price_range", Currency:FormatMajor(minimum), Currency:FormatMajor(maximum)
	end

	Vars:Set(ply, "hitPrice", Currency:ToMinor(amount))

	return true, "hitman.price_set", Currency:FormatMajor(amount)
end

function Hitman:CheckParties(customer, hitman, target)
	if not IsValid(hitman) or not IsValid(target) then return false, "core.invalid_target" end
	if customer == hitman then return false, "hitman.own_contract" end
	if customer == target then return false, "hitman.self_target" end
	if hitman == target then return false, "hitman.own_hitman" end
	if not self:IsHitman(hitman) then return false, "hitman.not_a_hitman", hitman:Nick() end
	if self:IsBusy(hitman) then return false, "hitman.busy", hitman:Nick() end
	if not hitman:Alive() or isArrested(hitman) then return false, "hitman.unavailable", hitman:Nick() end

	return true
end

function Hitman:CheckLimits(customer, hitman, target)
	local range = Config:Get("hitman.range")
	local customerReady = self.customerReady[customer:SteamID64()] or 0
	local targetReady = self.targetReady[target:SteamID64()] or 0

	if range > 0 and customer:GetPos():DistToSqr(hitman:GetPos()) > range * range then return false, "core.too_far" end
	if customerReady > CurTime() then return false, "hitman.customer_cooldown", remaining(customerReady) end
	if targetReady > CurTime() then return false, "hitman.target_cooldown", target:Nick(), remaining(targetReady) end

	return true
end

function Hitman:IsCustomer(ply)
	for _, offer in pairs(self.pending) do
		if offer.customer == ply then return true end
	end

	for _, contract in pairs(self.contracts) do
		if contract.customer == ply then return true end
	end

	return false
end

function Hitman:CanRequest(customer, hitman, target, quoted)
	local ok, problem, first, second = self:CheckParties(customer, hitman, target)
	if not ok then return false, problem, first, second end

	ok, problem, first, second = self:CheckLimits(customer, hitman, target)
	if not ok then return false, problem, first, second end

	local price = self:GetPrice(hitman)
	local waiting = self.offerCooldown:Remaining(customer)

	if self:IsCustomer(customer) then return false, "hitman.customer_busy" end
	if waiting > 0 then return false, "hitman.customer_cooldown", remaining(CurTime() + waiting) end
	if quoted and quoted ~= Currency:ToMinor(price) then return false, "hitman.price_changed", hitman:Nick(), Currency:FormatMajor(price) end
	if not Economy:CanAfford(customer, price) then return false, "economy.insufficient_funds" end

	local allowed, reason = Events:Query("CanRequestHit", customer, hitman, target, price)
	if allowed == false then return false, reason or "hitman.blocked" end

	return true, price
end

function Hitman:Request(customer, hitman, target, quoted)
	local ok, price, first, second = self:CanRequest(customer, hitman, target, quoted)
	if not ok then return false, price, first, second end

	local id = hitman:SteamID64()
	local votes = DarkRP.Services:Get("Votes")

	self.offerCooldown:Try(customer)
	self.pending[id] = {customer = customer, hitman = hitman, target = target, price = price}
	Events:Emit("HitRequested", customer, hitman, target, price)

	if not votes then
		self:Answer(id, true)

		return true
	end

	local vote, problem = votes:Start({
		id = VOTE_PREFIX .. id,
		question = "hitman.offer_question",
		args = {customer:Nick(), Currency:FormatMajor(price), target:Nick()},
		voters = {hitman},
		duration = Config:Get("hitman.acceptTime"),
		passRatio = ACCEPT_RATIO,
		minimumTurnout = 0,
		data = {kind = "hitman"},
		onResult = function(passed) self:Answer(id, passed) end,
	})

	if not vote then
		self.pending[id] = nil

		return false, problem
	end

	return true, "hitman.offer_sent", hitman:Nick()
end

function Hitman:Answer(id, accepted)
	local offer = self.pending[id]
	if not offer then return end

	self.pending[id] = nil

	local customer, hitman, target = offer.customer, offer.hitman, offer.target
	if not IsValid(customer) then return end

	if not accepted or not IsValid(hitman) then
		Commands:Reply(customer, "warning", "hitman.offer_declined", IsValid(hitman) and hitman:Nick() or "")

		return
	end

	local ok, problem, first, second = self:Accept(customer, hitman, target, offer.price)

	if not ok then
		Commands:Reply(customer, "error", problem, first, second)
	end
end

function Hitman:Accept(customer, hitman, target, price)
	local ok, problem, first, second = self:CheckParties(customer, hitman, target)
	if not ok then return false, problem, first, second end

	local paid, failure = Economy:TakeMoney(customer, price, {reason = "hit_payment", source = "hitman", actor = customer})
	if not paid then return false, failure end

	local id = hitman:SteamID64()
	local duration = Config:Get("hitman.duration")
	local label = Currency:FormatMajor(price)

	self.contracts[id] = {
		hitman = hitman,
		target = target,
		customer = customer,
		price = price,
		expiresAt = CurTime() + duration,
	}

	self.customerReady[customer:SteamID64()] = CurTime() + Config:Get("hitman.customerCooldown")
	self.targetReady[target:SteamID64()] = CurTime() + Config:Get("hitman.targetCooldown")
	Vars:Set(hitman, "hitTarget", target:EntIndex())
	Vars:Set(hitman, "hitExpires", CurTime() + duration)
	Vars:Set(hitman, "hitReward", Currency:ToMinor(price))
	MODULE:Timer(TIMER_PREFIX .. id, duration, 1, function() self:Fail(id, "expired") end)
	Commands:Reply(customer, "success", "hitman.accepted_customer", hitman:Nick(), target:Nick(), label)
	Commands:Reply(hitman, "success", "hitman.accepted_hitman", target:Nick(), label)
	Events:Emit("HitAccepted", hitman, target, customer, price)
	Events:Emit("Audit", "hitman", "accepted", {actor = customer, target = target, data = {hitman = id, price = price}})

	return true
end

function Hitman:Clear(id)
	local contract = self.contracts[id]
	if not contract then return nil end

	self.contracts[id] = nil
	MODULE:RemoveTimer(TIMER_PREFIX .. id)

	if IsValid(contract.hitman) then
		Vars:Set(contract.hitman, "hitTarget", 0)
		Vars:Set(contract.hitman, "hitExpires", 0)
		Vars:Set(contract.hitman, "hitReward", 0)
	end

	return contract
end

function Hitman:Complete(id)
	local contract = self:Clear(id)
	if not contract then return false end

	local hitman, customer, target = contract.hitman, contract.customer, contract.target
	local targetName = IsValid(target) and target:Nick() or ""

	Economy:AddMoney(hitman, contract.price, {reason = "hit_reward", source = "hitman"})
	Commands:Reply(hitman, "success", "hitman.completed_hitman", Currency:FormatMajor(contract.price))

	if IsValid(customer) then
		Commands:Reply(customer, "success", "hitman.completed_customer", hitman:Nick(), targetName)
	end

	Events:Emit("HitCompleted", hitman, target, customer, contract.price)
	Events:Emit("Audit", "hitman", "completed", {actor = hitman, target = target, data = {price = contract.price}})

	return true
end

function Hitman:Fail(id, reason)
	local contract = self:Clear(id)
	if not contract then return false end

	local hitman, customer, target = contract.hitman, contract.customer, contract.target
	local targetName = IsValid(target) and target:Nick() or ""
	local cause = Lang:Get(REASON_PREFIX .. reason)

	if IsValid(customer) then
		Economy:AddMoney(customer, contract.price, {reason = "hit_refund", source = "hitman"})
		Commands:Reply(customer, "warning", "hitman.refunded", targetName, cause, Currency:FormatMajor(contract.price))
	end

	if IsValid(hitman) then
		Commands:Reply(hitman, "warning", "hitman.failed", targetName, cause)
	end

	Events:Emit("HitFailed", hitman, target, customer, reason)

	return true
end

function Hitman:FailWhere(role, ply, reason)
	for id, contract in pairs(self.contracts) do
		if contract[role] == ply then
			self:Fail(id, reason)
		end
	end
end

function Hitman:Ask(customer, hitman, target, quoted)
	local ok, phrase, first, second = self:Request(customer, hitman, target, quoted)

	if not ok then
		Commands:Reply(customer, "error", phrase, first, second)
	elseif phrase then
		Commands:Reply(customer, "info", phrase, first, second)
	end

	return ok
end

MODULE:Receive("hitman/request", function(ply, hitman, target, quoted)
	Hitman:Ask(ply, hitman, target, quoted)
end)

MODULE:Hook("PlayerDeath", "resolve-contracts", function(victim, _, attacker)
	local contract = IsValid(attacker) and attacker:IsPlayer() and Hitman:GetContract(attacker)

	if contract and contract.target == victim then
		Hitman:Complete(attacker:SteamID64())
	end

	Hitman:FailWhere("hitman", victim, "hitman_died")
	Hitman:FailWhere("target", victim, "target_died")
end)

MODULE:On("PlayerDataUnloading", "end-contracts-on-leave", function(ply)
	Hitman.pending[ply:SteamID64()] = nil
	Hitman:FailWhere("customer", ply, "customer_left")
	Hitman:FailWhere("target", ply, "target_left")
	Hitman:FailWhere("hitman", ply, "hitman_left")
end)

MODULE:On("PlayerChangedJob", "end-contract-on-job-change", function(ply)
	if Hitman:IsHitman(ply) then return end

	Vars:Set(ply, "hitPrice", 0)
	Hitman:FailWhere("hitman", ply, "hitman_changed_job")
end)

MODULE:On("PlayerArrested", "end-contract-on-arrest", function(target)
	Hitman:FailWhere("hitman", target, "hitman_arrested")
end)

MODULE:Command("hitprice", {
	description = "Set the fee you charge for a contract.",
	playerOnly = true,
	args = {{name = "amount", type = "money"}},
	run = function(ply, args)
		local ok, phrase, first, second = Hitman:SetPrice(ply, args.amount)

		Commands:Reply(ply, ok and "success" or "error", phrase, first, second)
	end,
})

MODULE:Command("requesthit", {
	description = "Offer a hitman a contract on a player.",
	playerOnly = true,
	cooldown = 2,
	args = {{name = "hitman", type = "player"}, {name = "target", type = "player"}},
	run = function(ply, args)
		Hitman:Ask(ply, args.hitman, args.target)
	end,
})

MODULE:Command("abandonhit", {
	description = "Give up your current contract. The customer is refunded.",
	playerOnly = true,
	run = function(ply)
		if not Hitman:Fail(ply:SteamID64(), "abandoned") then
			Commands:Reply(ply, "error", "hitman.no_contract")
		end
	end,
})

MODULE:Command("cancelhit", {
	description = "Cancel a hitman's contract and refund the customer.",
	permission = "hitman.manage",
	audit = true,
	args = {{name = "hitman", type = "player"}},
	run = function(ply, args)
		if not Hitman:Fail(args.hitman:SteamID64(), "cancelled") then
			Commands:Reply(ply, "error", "hitman.no_contract")
		end
	end,
})
