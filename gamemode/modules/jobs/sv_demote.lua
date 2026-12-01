local MODULE = DarkRP.Modules:Get("jobs")
local Jobs = DarkRP.Jobs

local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Util = DarkRP.Util
local VOTE_PREFIX = "demote:"
local EMPTY = {}

function Jobs:Demote(target, options)
	options = options or EMPTY

	local job = self.byTeam[target:Team()]
	local default = self:GetDefault()

	if not job or job == default then return false, "jobs.demote_default", target:Nick() end

	local banTime = Config:Get("jobs.demoteBanTime")

	self:Assign(target, default, {force = true, silent = true})

	if banTime > 0 then
		self:Ban(target, job.id, {duration = banTime, reason = options.reason, actor = options.actor, silent = true})
	end

	Commands:Reply(target, "warning", "jobs.demoted", job.name)
	Events:Emit("PlayerDemoted", target, options.actor, options.reason, job)

	return true, nil, job
end

function Jobs:CanDemote(actor, target, reason)
	local job = self.byTeam[target:Team()]
	local minimum = Config:Get("jobs.demoteReasonLength")

	if actor == target then return false, "jobs.demote_self" end
	if not job or job == self:GetDefault() then return false, "jobs.demote_default", target:Nick() end
	if job.canDemote == false then return false, "jobs.demote_protected", target:Nick() end
	if #reason < minimum then return false, "jobs.demote_reason", minimum end

	local remaining = self:StateOf(actor).nextDemote - CurTime()

	if remaining > 0 then return false, "jobs.demote_cooldown", Util.FormatDuration(math.ceil(remaining)) end

	local allowed, problem = Events:Query("CanPlayerDemote", actor, target, reason)
	if allowed == false then return false, problem or "jobs.blocked" end

	return true
end

function Jobs:FinishDemoteVote(actor, target, job, reason, passed)
	if not IsValid(target) then return end

	local stillHolds = self.byTeam[target:Team()] == job

	if not passed or not stillHolds then
		if IsValid(actor) then
			Commands:Reply(actor, "error", "jobs.demote_failed", target:Nick())
		end

		return
	end

	local name = target:Nick()

	self:Demote(target, {actor = actor, reason = reason})

	local notify = DarkRP.Services:Get("Notify")
	if not notify then return end

	notify:Broadcast({type = "info", phrase = "jobs.demote_passed", args = {name, job.name}})
end

function Jobs:StartDemoteVote(actor, target, reason)
	local votes = DarkRP.Services:Get("Votes")
	if not votes then return false, "jobs.demote_unavailable" end

	local ok, problem, detail = self:CanDemote(actor, target, reason)
	if not ok then return false, problem, detail end

	local job = self.byTeam[target:Team()]

	local vote, failure = votes:Start({
		id = VOTE_PREFIX .. target:SteamID64(),
		question = "jobs.demote_question",
		args = {target:Nick(), job.name, reason},
		exclude = {target, actor},
		initiator = actor,
		duration = Config:Get("jobs.demoteDuration"),
		data = {kind = "demote", job = job.id},
		onResult = function(passed) self:FinishDemoteVote(actor, target, job, reason, passed) end,
	})

	if not vote then return false, failure end

	self:StateOf(actor).nextDemote = CurTime() + Config:Get("jobs.demoteCooldown")
	Events:Emit("Audit", "jobs", "demote_vote", {actor = actor, target = target, data = {job = job.id, reason = reason}})

	return true
end

MODULE:Command("demote", {
	description = "Start a vote to demote a player from their job.",
	playerOnly = true,
	cooldown = 2,
	args = {{name = "target", type = "player"}, {name = "reason", type = "text"}},
	run = function(ply, args)
		local ok, problem, detail = Jobs:StartDemoteVote(ply, args.target, args.reason)

		if not ok then
			Commands:Reply(ply, "error", problem, detail)

			return
		end

		Commands:Reply(ply, "info", "jobs.demote_started", args.target:Nick())
	end,
})
