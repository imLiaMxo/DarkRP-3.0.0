local MODULE = DarkRP.Modules:Get("voting")
local Votes = DarkRP.Votes

local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local Services = DarkRP.Services
local Util = DarkRP.Util
local POLL_ID = "poll"
local MIN_LENGTH = 4

Votes.nextPoll = Votes.nextPoll or 0

local function clean(text)
	local chat = Services:Get("Chat")

	if chat then return chat:Sanitize(text) end

	return string.Trim(Util.CleanUtf8(text))
end

function Votes:CanStartPoll(ply, text)
	local staff = Permissions:Has(ply, "voting.manage")
	local wait = self.nextPoll - CurTime()

	if not Config:Get("voting.polls") and not staff then return false, "voting.polls_disabled" end
	if not Permissions:Has(ply, "voting.poll") then return false, "core.no_permission" end
	if self:IsRunning(POLL_ID) then return false, "voting.poll_running" end
	if #text < MIN_LENGTH then return false, "voting.poll_short" end
	if #text > self.MAX_POLL_LENGTH then return false, "voting.poll_long", self.MAX_POLL_LENGTH end
	if wait > 0 and not staff then return false, "voting.poll_wait", Util.FormatDuration(math.ceil(wait)) end

	local allowed, reason = Events:Query("CanStartPoll", ply, text)
	if allowed == false then return false, reason or "voting.blocked" end

	return true
end

function Votes:StartPoll(ply, question)
	local text = Events:Reduce("FilterPollText", clean(question), ply)
	local ok, problem, detail = self:CanStartPoll(ply, text)
	if not ok then return false, problem, detail end

	local vote, failure

	vote, failure = self:Start({
		id = POLL_ID,
		question = "voting.poll_question",
		args = {ply:Nick(), text},
		initiator = ply,
		cancelWithInitiator = false,
		duration = Config:Get("voting.pollDuration"),
		data = {kind = "poll", text = text},
		onResult = function(passed, yes, no, cancelled)
			Events:Emit("PollFinished", vote, passed, yes, no, cancelled)
		end,
	})

	if not vote then return false, failure end

	self.nextPoll = vote.endsAt + Config:Get("voting.pollCooldown")
	Events:Emit("PollStarted", ply, text, vote)
	Events:Emit("Audit", "voting", "poll", {actor = ply, data = {text = text}})

	return true, nil, vote
end

function Votes:CancelAll()
	local cancelled = 0

	for _, vote in ipairs(self:GetActive()) do
		if self:Cancel(vote) then
			cancelled = cancelled + 1
		end
	end

	return cancelled
end

MODULE:Command("vote", {
	description = "Ask everyone on the server a yes or no question.",
	playerOnly = true,
	cooldown = 2,
	aliases = {"poll"},
	args = {{name = "question", type = "text"}},
	run = function(ply, args)
		local ok, problem, detail = Votes:StartPoll(ply, args.question)

		if not ok then
			Commands:Reply(ply, "error", problem, detail)

			return
		end

		Commands:Reply(ply, "info", "voting.poll_started")
	end,
})

MODULE:Command("cancelvotes", {
	description = "Cancel every vote that is running.",
	permission = "voting.manage",
	audit = true,
	aliases = {"cancelvote", "forcecancelvote"},
	run = function(actor)
		local cancelled = Votes:CancelAll()

		if cancelled == 0 then
			Commands:Reply(actor, "error", "voting.cancel_none")

			return
		end

		Commands:Reply(actor, "success", "voting.cancel_done", cancelled)
	end,
})
