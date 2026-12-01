local MODULE = DarkRP.Modules:Get("voting")
local Votes = DarkRP.Votes

local Net = DarkRP.Net
local Lang = DarkRP.Lang
local Events = DarkRP.Events
local EXPIRY_GRACE = 5

local RESULT_PHRASES = {
	passed = "voting.result_passed",
	failed = "voting.result_failed",
	cancelled = "voting.result_cancelled",
}

local RESULT_TYPES = {
	passed = "success",
	failed = "warning",
	cancelled = "info",
}

Votes.active = Votes.active or {}

function Votes:GetActive()
	local list = {}

	for _, vote in pairs(self.active) do
		list[#list + 1] = vote
	end

	table.sort(list, function(left, right) return left.startedAt < right.startedAt end)

	return list
end

function Votes:Cast(handle, answer)
	local vote = self.active[handle]

	if not vote or vote.answered ~= nil then return false end
	if not Net:SendToServer("voting/cast", handle, answer) then return false end

	vote.answered = answer
	Events:Emit("VoteAnswered", vote)

	return true
end

function Votes:AnswerNext(answer)
	for _, vote in ipairs(self:GetActive()) do
		if vote.answered == nil then return self:Cast(vote.handle, answer) end
	end

	return false
end

function Votes:Expire()
	local now = RealTime()
	local expired = false

	for handle, vote in pairs(self.active) do
		if vote.endsAt + EXPIRY_GRACE < now then
			self.active[handle] = nil
			expired = true
		end
	end

	return expired
end

local function announce(vote, result, yes, no)
	local notify = DarkRP.Services:Get("Notify")
	if not notify then return end

	local arguments = result == "cancelled" and {vote.text} or {yes, no, vote.text}

	notify:Push({type = RESULT_TYPES[result], phrase = RESULT_PHRASES[result], args = arguments})
end

MODULE:Receive("voting/start", function(handle, question, arguments, duration)
	local now = RealTime()

	local vote = {
		handle = handle,
		text = Lang:Get(question, unpack(arguments)),
		duration = duration,
		startedAt = now,
		endsAt = now + duration,
	}

	Votes.active[handle] = vote
	Events:Emit("VoteStarted", vote)
end)

MODULE:Receive("voting/end", function(handle, result, yes, no)
	local vote = Votes.active[handle]
	if not vote then return end

	Votes.active[handle] = nil
	announce(vote, result, yes, no)
	Events:Emit("VoteFinished", vote, result, yes, no)
end)
