local MODULE = DarkRP.Modules:Get("jobs")
local Jobs = DarkRP.Jobs

local Database = DarkRP.Database
local Events = DarkRP.Events
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local TABLE_NAME = "darkrp_job_bans"
local PERMANENT = 0
local REASON_LENGTH = 128
local EMPTY = {}

MODULE:Table(TABLE_NAME, {
	columns = {
		{"steamid", "steamid"},
		{"job_id", "string", length = 64},
		{"expires", "time"},
		{"banned_by", "string", length = 32, nullable = true},
		{"reason", "string", length = REASON_LENGTH},
		{"created_at", "time"},
	},
	primary = {"steamid", "job_id"},
})

local function isActive(expires, now)
	return expires == PERMANENT or expires > now
end

function Jobs:IsBanned(ply, jobId)
	local state = self:StateOf(ply)
	local expires = state.bans[jobId]
	if expires == nil then return false end

	local now = os.time()

	if isActive(expires, now) then
		return true, expires == PERMANENT and 0 or expires - now
	end

	state.bans[jobId] = nil
	Database:QueueDelete(TABLE_NAME, {steamid = ply:SteamID64(), job_id = jobId})

	return false
end

function Jobs:Ban(identity, jobId, options)
	options = options or EMPTY

	local steamId = Util.SteamId64(identity)
	local job = self.jobs[jobId]

	if not steamId then return false, "core.invalid_target" end
	if not job then return false, "jobs.unknown", tostring(jobId) end

	local duration = options.duration
	local expires = duration and duration > 0 and os.time() + duration or PERMANENT

	Database:QueueUpsert(TABLE_NAME, {
		steamid = steamId,
		job_id = jobId,
		expires = expires,
		banned_by = Util.SteamId64(options.actor),
		reason = string.sub(options.reason or "", 1, REASON_LENGTH),
		created_at = os.time(),
	})

	Events:Emit("Audit", "jobs", "job_ban", {
		actor = options.actor,
		target = steamId,
		data = {job = jobId, expires = expires, reason = options.reason},
	})

	Events:Emit("PlayerJobBanned", steamId, job, expires, options.actor)

	local ply = PlayerData:GetOnline(steamId)
	if not ply then return true end

	self:StateOf(ply).bans[jobId] = expires

	local default = self:GetDefault()

	if ply:Team() == job.team and default and default ~= job then
		self:Assign(ply, default, {force = true})
	end

	if not options.silent then
		Commands:Reply(ply, "warning", "jobs.ban_notice", job.name)
	end

	return true
end

function Jobs:Unban(identity, jobId, options)
	options = options or EMPTY

	local steamId = Util.SteamId64(identity)
	local job = self.jobs[jobId]

	if not steamId then return false, "core.invalid_target" end
	if not job then return false, "jobs.unknown", tostring(jobId) end

	local ply = PlayerData:GetOnline(steamId)

	if ply then
		self:StateOf(ply).bans[jobId] = nil
	end

	Database:QueueDelete(TABLE_NAME, {steamid = steamId, job_id = jobId})
	Events:Emit("Audit", "jobs", "job_unban", {actor = options.actor, target = steamId, data = {job = jobId}})
	Events:Emit("PlayerJobUnbanned", steamId, job, options.actor)

	return true
end

function Jobs:GetBans(identity, callback)
	local steamId = Util.SteamId64(identity)

	if not steamId then
		callback({})

		return
	end

	Database:Flush(function()
		Database:Select(TABLE_NAME, {where = {steamid = steamId}}, function(rows)
			local now = os.time()
			local bans = {}

			for _, row in ipairs(rows) do
				if isActive(row.expires, now) then
					bans[#bans + 1] = row
				end
			end

			callback(bans)
		end, function() callback({}) end)
	end)
end

PlayerData:RegisterLoader("jobs", function(ply, steamId, done)
	Database:Select(TABLE_NAME, {where = {steamid = steamId}}, function(rows)
		if not IsValid(ply) then
			done(false)

			return
		end

		local state = Jobs:StateOf(ply)
		local now = os.time()

		for _, row in ipairs(rows) do
			if isActive(row.expires, now) then
				state.bans[row.job_id] = row.expires
			else
				Database:QueueDelete(TABLE_NAME, {steamid = steamId, job_id = row.job_id})
			end
		end

		done(true)
	end, function() done(false) end)
end)
