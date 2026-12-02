local MODULE = DarkRP.Modules:Get("jobs")
local Jobs = DarkRP.Jobs

local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Services = DarkRP.Services
local Util = DarkRP.Util
local REQUEST_PREFIX = "license:"
local REVOKE_PREFIX = "revoke-license:"
local MAX_NAMES = 3

local function namesOf(players)
	local names = {}

	for i = 1, math.min(#players, MAX_NAMES) do
		names[i] = players[i]:Nick()
	end

	return table.concat(names, ", ")
end

function Jobs:CanRequestLicense(ply, issuer)
	local state = self:StateOf(ply)
	local wait = (state.nextLicenseRequest or 0) - CurTime()
	local issuers, flag = self:LicenseIssuers()

	if self:HasLicense(ply) then return false, "jobs.license_own" end
	if wait > 0 then return false, "jobs.license_wait", Util.FormatDuration(math.ceil(wait)) end
	if not flag then return false, "jobs.license_no_issuer" end
	if not self:HasFlag(issuer, flag) then return false, "jobs.license_ask", namesOf(issuers) end

	local allowed, reason = Events:Query("CanRequestLicense", ply, issuer)
	if allowed == false then return false, reason or "jobs.blocked" end

	return true
end

function Jobs:FinishLicenseRequest(ply, issuer, passed)
	if not IsValid(ply) then return end

	local granted = passed and IsValid(issuer) and self:CanGrantLicense(issuer) and not self:HasLicense(ply)

	if not granted then
		Commands:Reply(ply, "error", "jobs.license_refused", IsValid(issuer) and issuer:Nick() or "")

		return
	end

	self:SetLicense(ply, true, issuer)
	Commands:Reply(issuer, "success", "jobs.license_given", ply:Nick())
	Commands:Reply(ply, "success", "jobs.license_received", issuer:Nick())
end

function Jobs:RequestLicense(ply, issuer)
	local votes = Services:Get("Votes")
	if not votes then return false, "jobs.license_unavailable" end

	local id = REQUEST_PREFIX .. ply:SteamID64()
	if votes:IsRunning(id) then return false, "jobs.license_pending" end

	local ok, problem, detail = self:CanRequestLicense(ply, issuer)
	if not ok then return false, problem, detail end

	local vote, failure = votes:Start({
		id = id,
		question = "jobs.license_question",
		args = {ply:Nick()},
		voters = {issuer},
		initiator = ply,
		duration = Config:Get("jobs.licenseRequestTime"),
		data = {kind = "license_request"},
		onResult = function(passed) self:FinishLicenseRequest(ply, issuer, passed) end,
	})

	if not vote then return false, failure end

	self:StateOf(ply).nextLicenseRequest = CurTime() + Config:Get("jobs.licenseRequestCooldown")
	Events:Emit("PlayerRequestedLicense", ply, issuer)

	return true
end

function Jobs:CanVoteLicense(actor, target, reason)
	local minimum = Config:Get("jobs.demoteReasonLength")
	local wait = self:StateOf(actor).nextDemote - CurTime()

	if actor == target then return false, "jobs.license_vote_self" end
	if not self:HasLicense(target) then return false, "jobs.license_none", target:Nick() end
	if not self:StateOf(target).grantedLicense then return false, "jobs.license_job", target:Nick() end
	if #reason < minimum then return false, "jobs.demote_reason", minimum end
	if wait > 0 then return false, "jobs.demote_cooldown", Util.FormatDuration(math.ceil(wait)) end

	local allowed, problem = Events:Query("CanVoteLicense", actor, target, reason)
	if allowed == false then return false, problem or "jobs.blocked" end

	return true
end

function Jobs:FinishLicenseVote(actor, target, passed)
	if not IsValid(target) then return end

	if not passed or not self:StateOf(target).grantedLicense then
		if IsValid(actor) then
			Commands:Reply(actor, "error", "jobs.license_vote_failed", target:Nick())
		end

		return
	end

	self:SetLicense(target, false, IsValid(actor) and actor or nil)
	Commands:Reply(target, "warning", "jobs.license_vote_lost")

	if Config:Get("jobs.licenseVoteStrips") and target:Alive() then
		self:Equip(target, true)
	end

	local notify = Services:Get("Notify")
	if not notify then return end

	notify:Broadcast({type = "info", phrase = "jobs.license_vote_passed", args = {target:Nick()}})
end

function Jobs:StartLicenseVote(actor, target, reason)
	local votes = Services:Get("Votes")
	if not votes then return false, "jobs.license_unavailable" end

	local ok, problem, detail = self:CanVoteLicense(actor, target, reason)
	if not ok then return false, problem, detail end

	local vote, failure = votes:Start({
		id = REVOKE_PREFIX .. target:SteamID64(),
		question = "jobs.license_vote_question",
		args = {target:Nick(), reason},
		exclude = {target, actor},
		initiator = actor,
		duration = Config:Get("jobs.demoteDuration"),
		data = {kind = "license_vote"},
		onResult = function(passed) self:FinishLicenseVote(actor, target, passed) end,
	})

	if not vote then return false, failure end

	self:StateOf(actor).nextDemote = CurTime() + Config:Get("jobs.demoteCooldown")
	Events:Emit("Audit", "jobs", "license_vote", {actor = actor, target = target, data = {reason = reason}})

	return true
end

MODULE:Command("requestlicense", {
	description = "Ask the official you are looking at for a gun licence.",
	playerOnly = true,
	cooldown = 2,
	args = {{name = "official", type = "player", optional = true}},
	run = function(ply, args)
		local issuer, missing = Jobs:LicenseTarget(ply, args.official)

		if not issuer then
			Commands:Reply(ply, "error", missing)

			return
		end

		local ok, problem, detail = Jobs:RequestLicense(ply, issuer)

		if not ok then
			Commands:Reply(ply, "error", problem, detail)

			return
		end

		Commands:Reply(ply, "info", "jobs.license_requested", issuer:Nick())
	end,
})

MODULE:Command("demotelicense", {
	description = "Start a vote to take away a player's gun licence.",
	playerOnly = true,
	cooldown = 2,
	aliases = {"votelicense"},
	args = {{name = "target", type = "player"}, {name = "reason", type = "text"}},
	run = function(ply, args)
		local ok, problem, detail = Jobs:StartLicenseVote(ply, args.target, args.reason)

		if not ok then
			Commands:Reply(ply, "error", problem, detail)

			return
		end

		Commands:Reply(ply, "info", "jobs.license_vote_started", args.target:Nick())
	end,
})
