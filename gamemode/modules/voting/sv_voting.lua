local MODULE = DarkRP.Modules:Get("voting")
local Votes = DarkRP.Votes

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local PlayerData = DarkRP.PlayerData
local TIMER_PREFIX = "vote-"
local EMPTY = {}

Votes.active = Votes.active or {}
Votes.byId = Votes.byId or {}
Votes.lastHandle = Votes.lastHandle or 0

local function reportResultError(err)
	ErrorNoHaltWithStack(err)
end

local function toSet(players)
	local set = {}

	for key, value in pairs(players or EMPTY) do
		set[isentity(key) and key or value] = true
	end

	return set
end

local function isEligible(ply, excluded)
	return IsValid(ply) and not excluded[ply] and not ply:IsBot() and PlayerData:IsLoaded(ply)
end

local function collectVoters(candidates, excluded)
	local voters, total = {}, 0

	local function consider(ply)
		if voters[ply] or not isEligible(ply, excluded) then return end

		voters[ply] = true
		total = total + 1
	end

	if candidates then
		for _, ply in ipairs(candidates) do
			consider(ply)
		end
	else
		for _, ply in player.Iterator() do
			consider(ply)
		end
	end

	return voters, total
end

local function stringify(arguments)
	local strings = {}

	for i = 1, math.min(#arguments, Votes.MAX_ARGUMENTS) do
		strings[i] = tostring(arguments[i])
	end

	return strings
end

local function recipientsOf(vote)
	local recipients = {}

	for ply in pairs(vote.voters) do
		if IsValid(ply) then
			recipients[#recipients + 1] = ply
		end
	end

	return recipients
end

function Votes:NextHandle()
	local handle = self.lastHandle

	repeat
		handle = handle % self.MAX_HANDLE + 1
	until not self.active[handle]

	self.lastHandle = handle

	return handle
end

function Votes:Get(id)
	return self.byId[id]
end

function Votes:IsRunning(id)
	return self.byId[id] ~= nil
end

function Votes:GetActive()
	local list = {}

	for _, vote in pairs(self.active) do
		list[#list + 1] = vote
	end

	table.sort(list, function(left, right) return left.startedAt < right.startedAt end)

	return list
end

function Votes:CountOpen()
	local count = 0

	for _, vote in pairs(self.active) do
		if not vote.targeted then
			count = count + 1
		end
	end

	return count
end

function Votes:CountFor(ply)
	local count = 0

	for _, vote in pairs(self.active) do
		if vote.voters[ply] then
			count = count + 1
		end
	end

	return count
end

function Votes:Busiest(voters)
	local most = 0

	for ply in pairs(voters) do
		most = math.max(most, self:CountFor(ply))
	end

	return most
end

function Votes:Start(options)
	local id = options.id
	local targeted = options.voters ~= nil
	local limit = Config:Get("voting.maxActive")

	if id and self.byId[id] then return nil, "voting.already_running" end
	if not targeted and self:CountOpen() >= limit then return nil, "voting.too_many" end

	local allowed, reason = Events:Query("CanStartVote", options)
	if allowed == false then return nil, reason or "voting.blocked" end

	local voters, total = collectVoters(options.voters, toSet(options.exclude))

	if total == 0 then return nil, "voting.no_voters" end
	if targeted and self:Busiest(voters) >= limit then return nil, "voting.too_many" end

	local duration = math.Clamp(math.floor(options.duration or Config:Get("voting.duration")), 1, self.MAX_DURATION)
	local handle = self:NextHandle()

	local vote = {
		handle = handle,
		id = id,
		question = options.question,
		args = stringify(options.args or EMPTY),
		voters = voters,
		targeted = targeted,
		answers = {},
		total = total,
		yes = 0,
		no = 0,
		duration = duration,
		startedAt = CurTime(),
		endsAt = CurTime() + duration,
		passRatio = options.passRatio or Config:Get("voting.passRatio"),
		minimumTurnout = options.minimumTurnout or Config:Get("voting.minimumTurnout"),
		initiator = options.initiator,
		cancelWithInitiator = options.cancelWithInitiator,
		onResult = options.onResult,
		data = options.data,
	}

	self.active[handle] = vote

	if id then
		self.byId[id] = vote
	end

	MODULE:Timer(TIMER_PREFIX .. handle, duration, 1, function() self:Finish(vote) end)
	Net:Send("voting/start", recipientsOf(vote), handle, vote.question, vote.args, duration)
	Events:Emit("VoteStarted", vote)

	return vote
end

function Votes:Outcome(vote)
	local cast = vote.yes + vote.no

	if cast == 0 or vote.total == 0 then return false end
	if cast / vote.total < vote.minimumTurnout then return false end

	return vote.yes / cast > vote.passRatio
end

function Votes:Finish(vote, cancelled)
	if vote.finished then return end

	vote.finished = true
	vote.cancelled = cancelled == true
	vote.passed = not vote.cancelled and self:Outcome(vote)
	self.active[vote.handle] = nil

	if vote.id and self.byId[vote.id] == vote then
		self.byId[vote.id] = nil
	end

	MODULE:RemoveTimer(TIMER_PREFIX .. vote.handle)

	local result = vote.cancelled and "cancelled" or (vote.passed and "passed" or "failed")

	Net:Send("voting/end", recipientsOf(vote), vote.handle, result, vote.yes, vote.no)
	Events:Emit("VoteFinished", vote, vote.passed, vote.cancelled)

	if vote.onResult then
		xpcall(vote.onResult, reportResultError, vote.passed, vote.yes, vote.no, vote.cancelled)
	end
end

function Votes:Cancel(target)
	local vote = istable(target) and target or self.byId[target] or self.active[target]
	if not vote or vote.finished then return false end

	self:Finish(vote, true)

	return true
end

function Votes:Cast(ply, handle, answer)
	local vote = self.active[handle]

	if not vote then return false, "voting.unknown" end
	if not vote.voters[ply] then return false, "voting.not_eligible" end
	if vote.answers[ply] ~= nil then return false, "voting.already_voted" end

	vote.answers[ply] = answer

	if answer then
		vote.yes = vote.yes + 1
	else
		vote.no = vote.no + 1
	end

	Events:Emit("VoteCast", vote, ply, answer)

	if vote.yes + vote.no >= vote.total then
		self:Finish(vote)
	end

	return true
end

function Votes:RemoveVoter(vote, ply)
	if not vote.voters[ply] then return end

	local answer = vote.answers[ply]

	vote.voters[ply] = nil
	vote.answers[ply] = nil
	vote.total = vote.total - 1

	if answer == true then
		vote.yes = vote.yes - 1
	elseif answer == false then
		vote.no = vote.no - 1
	end

	if vote.total == 0 or vote.yes + vote.no >= vote.total then
		self:Finish(vote)
	end
end

function Votes:Forget(ply)
	for _, vote in pairs(self.active) do
		if vote.initiator == ply and vote.cancelWithInitiator ~= false then
			self:Finish(vote, true)
		else
			self:RemoveVoter(vote, ply)
		end
	end
end

MODULE:Receive("voting/cast", function(ply, handle, answer)
	Votes:Cast(ply, handle, answer)
end)

MODULE:Hook("PlayerDisconnected", "forget-voter", function(ply)
	Votes:Forget(ply)
end)

MODULE:OnUnload(function()
	for _, vote in pairs(Votes.active) do
		Votes:Finish(vote, true)
	end
end)
