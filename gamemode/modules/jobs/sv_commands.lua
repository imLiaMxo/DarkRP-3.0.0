local MODULE = DarkRP.Modules:Get("jobs")
local Jobs = DarkRP.Jobs

local Events = DarkRP.Events
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local Lang = DarkRP.Lang

local function durationSuffix(duration)
	if not duration or duration <= 0 then return "" end

	return Lang:Get("jobs.duration_suffix", Util.FormatDuration(duration))
end

local function describe(steamId)
	local ply = PlayerData:GetOnline(steamId)

	return ply and ply:Nick() or steamId
end

local function whenOutranking(actor, steamId, proceed)
	Permissions:Outranks(actor, steamId, function(allowed)
		if allowed then
			proceed()
		else
			Commands:Reply(actor, "error", "permissions.outranked")
		end
	end)
end

local function removeJobCommands(jobId)
	for name, definition in pairs(Commands.registry) do
		if definition.jobId == jobId then
			Commands:Remove(name)
		end
	end
end

local function registerJobCommands(job)
	removeJobCommands(job.id)

	for _, name in ipairs(Jobs:Commands(job)) do
		if Commands:Find(name) then
			MODULE:Warn("command '%s' for job '%s' is already in use", name, job.id)
		else
			MODULE:Command(name, {
				description = Lang:Get("jobs.job_command", job.name),
				playerOnly = true,
				hidden = true,
				jobId = job.id,
				run = function(ply) Jobs:Request(ply, job.id) end,
			})
		end
	end
end

Commands:RegisterType("job", function(_, text)
	local job = Jobs:Find(text)
	if not job then return nil, "jobs.unknown", text end

	return job
end)

MODULE:Command("job", {
	description = "Change to another job.",
	playerOnly = true,
	args = {{name = "job", type = "job"}},
	run = function(ply, args)
		Jobs:Request(ply, args.job)
	end,
})

MODULE:Command("setjob", {
	description = "Put a player into a job, ignoring limits.",
	permission = "jobs.manage",
	audit = true,
	args = {{name = "target", type = "player"}, {name = "job", type = "job"}},
	run = function(actor, args)
		if not Permissions:CanTarget(actor, args.target) then
			Commands:Reply(actor, "error", "permissions.outranked")

			return
		end

		local ok, problem, detail = Jobs:SetJob(args.target, args.job, {force = true})

		if not ok then
			Commands:Reply(actor, "error", Jobs:DescribeProblem(problem, detail))

			return
		end

		Events:Emit("Audit", "jobs", "set_job", {actor = actor, target = args.target, data = {job = args.job.id}})
		Commands:Reply(actor, "success", "jobs.forced", args.target:Nick(), args.job.name)
	end,
})

MODULE:Command("jobban", {
	description = "Ban a player from a job.",
	permission = "jobs.manage",
	audit = true,
	args = {
		{name = "target", type = "steamid"},
		{name = "job", type = "job"},
		{name = "duration", type = "duration", optional = true},
		{name = "reason", type = "text", optional = true},
	},
	run = function(actor, args)
		whenOutranking(actor, args.target, function()
			local ok, problem, detail = Jobs:Ban(args.target, args.job.id, {
				duration = args.duration,
				reason = args.reason,
				actor = actor,
			})

			if not ok then
				Commands:Reply(actor, "error", problem, detail)

				return
			end

			Commands:Reply(actor, "success", "jobs.ban_added", describe(args.target), args.job.name, durationSuffix(args.duration))
		end)
	end,
})

MODULE:Command("jobunban", {
	description = "Lift a job ban.",
	permission = "jobs.manage",
	audit = true,
	args = {{name = "target", type = "steamid"}, {name = "job", type = "job"}},
	run = function(actor, args)
		whenOutranking(actor, args.target, function()
			local ok, problem, detail = Jobs:Unban(args.target, args.job.id, {actor = actor})

			if not ok then
				Commands:Reply(actor, "error", problem, detail)

				return
			end

			Commands:Reply(actor, "success", "jobs.ban_removed", describe(args.target), args.job.name)
		end)
	end,
})

MODULE:On("JobRegistered", "register-job-command", registerJobCommands)

MODULE:On("JobRemoved", "remove-job-command", function(job)
	removeJobCommands(job.id)
end)

for _, job in ipairs(Jobs:GetAll()) do
	registerJobCommands(job)
end
