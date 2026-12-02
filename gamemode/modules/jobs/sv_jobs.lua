local MODULE = DarkRP.Modules:Get("jobs")
local Jobs = DarkRP.Jobs

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Currency = DarkRP.Currency
local Permissions = DarkRP.Permissions
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local Lang = DarkRP.Lang
local VOTE_PREFIX = "job:"
local LAST_JOB_KEY = "last_job"
local MODELS_KEY = "job_models"
local EMPTY = {}

Jobs.states = Jobs.states or setmetatable({}, {__mode = "k"})
Jobs.LAST_JOB_KEY = LAST_JOB_KEY

function Jobs:StateOf(ply)
	local state = self.states[ply]
	if state then return state end

	state = {bans = {}, models = {}, nextChange = 0, nextVote = 0, nextDemote = 0, grantedLicense = false}
	self.states[ply] = state

	return state
end

local function requirementNames(job)
	local names = {}

	for _, id in ipairs(istable(job.from) and job.from or {job.from}) do
		local required = Jobs.jobs[id]

		names[#names + 1] = required and required.name or id
	end

	return table.concat(names, ", ")
end

local function meetsRequirement(job, current)
	if not job.from then return true end

	for _, id in ipairs(istable(job.from) and job.from or {job.from}) do
		if current and current.id == id then return true end
	end

	return false
end

function Jobs:CanBecome(ply, job, options)
	options = options or EMPTY

	if not PlayerData:IsLoaded(ply) then return false, "core.not_ready" end
	if ply:Team() == job.team then return false, "jobs.already" end
	if options.force then return true end
	if job.permission and not Permissions:Has(ply, job.permission) then return false, "core.no_permission" end

	local state = self:StateOf(ply)
	local banned, remaining = self:IsBanned(ply, job.id)

	if banned then return false, "jobs.banned", remaining end
	if self:IsFull(job) then return false, "jobs.full" end
	if not meetsRequirement(job, self.byTeam[ply:Team()]) then return false, "jobs.requires", requirementNames(job) end

	local missing = self:MissingPlaytime(ply, job)

	if missing > 0 and not Permissions:Has(ply, "jobs.playtime.bypass") then
		return false, "jobs.playtime_required", Util.FormatDuration(missing)
	end

	if not options.skipCooldown and state.nextChange > CurTime() then
		return false, "jobs.cooldown", Util.FormatDuration(math.ceil(state.nextChange - CurTime()))
	end

	if job.customCheck and not job.customCheck(ply) then return false, "jobs.custom_check_failed" end

	local allowed, reason = Events:Query("CanPlayerChangeJob", ply, job)
	if allowed == false then return false, reason or "jobs.blocked" end

	return true
end

function Jobs:Announce(ply, job)
	local notify = DarkRP.Services:Get("Notify")
	if not notify or not Config:Get("jobs.announceChanges") then return end

	local others = {}

	for _, other in player.Iterator() do
		if other ~= ply and PlayerData:IsReady(other) then
			others[#others + 1] = other
		end
	end

	if #others == 0 then return end

	notify:Send(others, {type = "info", phrase = "jobs.announce", args = {ply:Nick(), job.name}})
end

function Jobs:RefreshLicense(ply, job)
	local state = self:StateOf(ply)

	if not Config:Get("jobs.keepLicense") then
		state.grantedLicense = false
	end

	Vars:Set(ply, "license", job.license == true or state.grantedLicense)
end

function Jobs:Refit(ply)
	if not ply:Alive() then return end

	if Config:Get("jobs.respawnOnChange") then
		Events:Emit("PlayerLosingWeapons", ply, "loadout")
		ply:KillSilent()
		ply:Spawn()

		return
	end

	self:Equip(ply, true)
	self:ApplyModel(ply)
end

function Jobs:Assign(ply, job, options)
	options = options or EMPTY

	local previous = self.byTeam[ply:Team()]
	local state = self:StateOf(ply)

	ply:SetTeam(job.team)
	Vars:Set(ply, "salary", Currency:ToMinor(job.salary) or 0)
	self:RefreshLicense(ply, job)

	if not options.force then
		state.nextChange = CurTime() + Config:Get("jobs.changeCooldown")
	end

	if Config:Get("jobs.persistJob") and PlayerData:IsLoaded(ply) then
		PlayerData:Set(ply, LAST_JOB_KEY, job.id)
	end

	self:Refit(ply)
	Events:Emit("PlayerChangedJob", ply, previous, job)

	if options.silent then return end

	Commands:Reply(ply, "success", "jobs.became", job.name)
	self:Announce(ply, job)
end

function Jobs:SetJob(ply, id, options)
	local job = istable(id) and id or self.jobs[id]
	if not job then return false, "jobs.unknown", tostring(id) end

	local ok, problem, detail = self:CanBecome(ply, job, options)
	if not ok then return false, problem, detail end

	self:Assign(ply, job, options)

	return true
end

function Jobs:FinishJobVote(ply, job, passed)
	if not IsValid(ply) then return end

	if not passed then
		Commands:Reply(ply, "error", "jobs.vote_failed", job.name)

		return
	end

	local ok, problem, detail = self:SetJob(ply, job, {skipCooldown = true})

	if not ok then
		Commands:Reply(ply, "error", self:DescribeProblem(problem, detail))
	end
end

function Jobs:StartJobVote(ply, job)
	local votes = DarkRP.Services:Get("Votes")
	local state = self:StateOf(ply)

	if not votes then
		self:Assign(ply, job)

		return true
	end

	if state.nextVote > CurTime() then
		return false, "jobs.vote_cooldown", Util.FormatDuration(math.ceil(state.nextVote - CurTime()))
	end

	local vote, problem = votes:Start({
		id = VOTE_PREFIX .. ply:SteamID64(),
		question = "jobs.vote_question",
		args = {ply:Nick(), job.name},
		exclude = {ply},
		initiator = ply,
		duration = Config:Get("jobs.voteDuration"),
		data = {kind = "job", job = job.id},
		onResult = function(passed) self:FinishJobVote(ply, job, passed) end,
	})

	if not vote and problem == "voting.no_voters" then
		self:Assign(ply, job)

		return true
	end

	if not vote then return false, problem end

	state.nextVote = CurTime() + Config:Get("jobs.voteCooldown")

	return nil, "jobs.vote_started", job.name
end

function Jobs:Request(ply, id)
	local job = istable(id) and id or self.jobs[id]

	if not job then
		Commands:Reply(ply, "error", "jobs.unknown", tostring(id))

		return false
	end

	local ok, problem, detail = self:CanBecome(ply, job)

	if ok and job.vote then
		ok, problem, detail = self:StartJobVote(ply, job)
	elseif ok then
		self:Assign(ply, job)
	end

	if ok == nil then
		Commands:Reply(ply, "info", problem, detail)

		return false
	end

	if not ok then
		Commands:Reply(ply, "error", self:DescribeProblem(problem, detail))

		return false
	end

	return true
end

function Jobs:DescribeProblem(problem, detail)
	if problem ~= "jobs.banned" then return problem, detail end

	local suffix = detail and detail > 0 and Lang:Get("jobs.banned_for", Util.FormatDuration(detail)) or ""

	return problem, suffix
end

function Jobs:Initialize(ply)
	local state = self:StateOf(ply)
	local current = self.byTeam[ply:Team()] or self:GetDefault()
	local remembered = Config:Get("jobs.persistJob") and self.jobs[PlayerData:Get(ply, LAST_JOB_KEY, "")]

	state.models = PlayerData:Get(ply, MODELS_KEY, {})

	local restorable = remembered and remembered ~= current and not remembered.vote and not remembered.resetOnDeath

	if restorable and self:CanBecome(ply, remembered, {skipCooldown = true}) then
		self:Assign(ply, remembered, {silent = true, force = true})

		return
	end

	if ply:Team() ~= current.team then
		ply:SetTeam(current.team)
	end

	Vars:Set(ply, "salary", Currency:ToMinor(current.salary) or 0)
	self:RefreshLicense(ply, current)
end

function Jobs:ChooseModel(ply, job, index)
	if not job.models[index] then return false end

	local state = self:StateOf(ply)

	state.models[job.id] = index
	PlayerData:Set(ply, MODELS_KEY, state.models)

	if self:Of(ply) == job and ply:Alive() then
		self:ApplyModel(ply)
	end

	return true
end

MODULE:Receive("jobs/request", function(ply, id)
	Jobs:Request(ply, id)
end)

MODULE:Receive("jobs/model", function(ply, id, index)
	local job = Jobs.jobs[id]
	if not job then return end

	Jobs:ChooseModel(ply, job, index)
end)

MODULE:Hook("PlayerInitialSpawn", "assign-default-job", function(ply)
	local default = Jobs:GetDefault()
	if not default then return end

	ply:SetTeam(default.team)
end)

MODULE:On("PlayerDataLoaded", "initialize-job", function(ply)
	Jobs:Initialize(ply)
end)

MODULE:On("PlayerDataUnloading", "forget-job-state", function(ply)
	Jobs.states[ply] = nil
end)

MODULE:On("JobRemoved", "vacate-removed-job", function(job)
	local default = Jobs:GetDefault()
	if not default then return end

	for _, ply in ipairs(team.GetPlayers(job.team)) do
		Jobs:Assign(ply, default, {force = true})
	end
end)
