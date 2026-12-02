local Legacy = DarkRP.Legacy

local QUESTION_PREFIX = "legacy-question:"
local RAW_PHRASE = "voting.raw"
local VOTE_KIND = "legacy_vote"
local QUESTION_KIND = "legacy_question"
local WIN = 1
local LOSS = -1
local DRAW = 0
local UNANSWERED = 0

local function nothing() end

local function outcome(vote, yes, no)
	local decided = hook.Run("getVoteResults", vote, yes, no)

	if decided ~= nil then return decided end
	if yes > no then return WIN end
	if no > yes then return LOSS end

	return DRAW
end

local function finishVote(vote, yes, no, cancelled)
	vote.yea = yes
	vote.nay = no

	if cancelled then
		vote:fail()

		return
	end

	vote:callback(outcome(vote, yes, no))
end

local function excludeUnwilling(vote)
	for _, ply in player.Iterator() do
		if not vote.exclude[ply] and hook.Run("canVote", ply, vote) == false then
			vote.exclude[ply] = true
		end
	end
end

local function kindOf(vote)
	return vote.data and vote.data.kind
end

function DarkRP.createVote(question, voteType, target, time, callback, excludeVoters, fail, extraInfo)
	Legacy:Deprecated("DarkRP.createVote", "DarkRP.Votes:Start")

	local votes = Legacy:Service("Votes")

	local vote = {
		question = question,
		votetype = voteType,
		target = target,
		time = time,
		callback = callback or nothing,
		fail = fail or nothing,
		exclude = excludeVoters or {[target] = true},
		voters = {},
		info = extraInfo,
		yea = 0,
		nay = 0,
	}

	if not votes then
		vote:fail()

		return nil
	end

	excludeUnwilling(vote)

	local started, problem = votes:Start({
		question = RAW_PHRASE,
		args = {tostring(question)},
		exclude = vote.exclude,
		duration = time,
		data = {kind = VOTE_KIND, legacy = vote},
		onResult = function(_, yes, no, cancelled) finishVote(vote, yes, no, cancelled) end,
	})

	if started then
		vote.id = started.handle
		hook.Run("onVoteStarted", vote)

		return vote
	end

	if problem == "voting.no_voters" then
		vote:callback(WIN)
	else
		vote:fail()
	end

	return nil
end

function DarkRP.destroyVotesWithEnt(entity)
	local votes = Legacy:Service("Votes")
	if not votes then return end

	for _, vote in ipairs(votes:GetActive()) do
		if kindOf(vote) == VOTE_KIND and vote.data.legacy.target == entity then
			votes:Cancel(vote)
		end
	end
end

function DarkRP.destroyLastVote()
	local votes = Legacy:Service("Votes")
	if not votes then return false end

	local active = votes:GetActive()

	for index = #active, 1, -1 do
		if kindOf(active[index]) == VOTE_KIND then return votes:Cancel(active[index]) end
	end

	return false
end

function DarkRP.createQuestion(question, id, target, delay, callback, fromPlayer, toPlayer, ...)
	Legacy:Deprecated("DarkRP.createQuestion", "DarkRP.Votes:Start")

	local votes = Legacy:Service("Votes")
	local extra, extraCount = {...}, select("#", ...)
	local voteId = QUESTION_PREFIX .. tostring(id)
	local answerWith = callback or nothing

	local function report(answer)
		answerWith(answer, target, fromPlayer, toPlayer, unpack(extra, 1, extraCount))
	end

	local function reportUnanswered()
		timer.Simple(0, function() report(UNANSWERED) end)
	end

	if not votes then
		reportUnanswered()

		return
	end

	votes:Cancel(voteId)

	local started = votes:Start({
		id = voteId,
		question = RAW_PHRASE,
		args = {tostring(question)},
		voters = {target},
		duration = delay,
		data = {kind = QUESTION_KIND, target = target},
		onResult = function(_, yes, no, cancelled)
			if cancelled then return end

			local answer = UNANSWERED

			if yes + no > 0 then
				answer = yes > 0
			end

			report(answer)
		end,
	})

	if not started then
		reportUnanswered()
	end
end

function DarkRP.destroyQuestion(id)
	local votes = Legacy:Service("Votes")

	if votes then
		votes:Cancel(QUESTION_PREFIX .. tostring(id))
	end
end

function DarkRP.destroyQuestionsWithEnt(entity)
	local votes = Legacy:Service("Votes")
	if not votes then return end

	for _, vote in ipairs(votes:GetActive()) do
		if kindOf(vote) == QUESTION_KIND and vote.data.target == entity then
			votes:Cancel(vote)
		end
	end
end
