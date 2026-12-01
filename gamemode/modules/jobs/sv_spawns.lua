local MODULE = DarkRP.Modules:Get("jobs")
local Jobs = DarkRP.Jobs

local Database = DarkRP.Database
local Events = DarkRP.Events
local Commands = DarkRP.Commands
local TABLE_NAME = "darkrp_job_spawns"
local CLEARANCE = 48
local SPAWN_LIFT = Vector(0, 0, 4)

Jobs.spawns = Jobs.spawns or {}

MODULE:Table(TABLE_NAME, {
	columns = {
		{"id", "bigint"},
		{"map", "string", length = 64},
		{"job", "string", length = 64},
		{"pos_x", "number"},
		{"pos_y", "number"},
		{"pos_z", "number"},
		{"yaw", "number"},
	},
	primary = {"id"},
	indexes = {{"map"}},
})

function Jobs:GetSpawns(jobId)
	return self.spawns[jobId] or {}
end

function Jobs:AddSpawn(jobId, position, yaw)
	local spawns = self.spawns[jobId] or {}

	spawns[#spawns + 1] = {position = Vector(position), yaw = yaw or 0}
	self.spawns[jobId] = spawns

	Database:QueueInsert(TABLE_NAME, {
		id = Database:NextId(),
		map = game.GetMap(),
		job = jobId,
		pos_x = position.x,
		pos_y = position.y,
		pos_z = position.z,
		yaw = yaw or 0,
	})

	Events:Emit("JobSpawnsChanged", jobId)

	return #spawns
end

function Jobs:ClearSpawns(jobId)
	self.spawns[jobId] = nil
	Database:QueueDelete(TABLE_NAME, {map = game.GetMap(), job = jobId})
	Events:Emit("JobSpawnsChanged", jobId)
end

function Jobs:SetSpawn(jobId, position, yaw)
	self:ClearSpawns(jobId)

	return self:AddSpawn(jobId, position, yaw)
end

local function isClear(position, ply)
	for _, other in player.Iterator() do
		local blocking = other ~= ply and other:Alive() and other:GetPos():DistToSqr(position) < CLEARANCE * CLEARANCE

		if blocking then return false end
	end

	return true
end

function Jobs:PickSpawn(ply, job)
	local spawns = self.spawns[job.id]
	if not spawns or #spawns == 0 then return nil end

	local first = math.random(#spawns)

	for offset = 0, #spawns - 1 do
		local spawn = spawns[(first + offset - 1) % #spawns + 1]

		if isClear(spawn.position, ply) then return spawn end
	end

	return spawns[first]
end

function Jobs:UseSpawn(ply)
	local job = self:Of(ply)
	local police = DarkRP.Services:Get("Police")

	if not job or (police and police:IsArrested(ply)) then return false end
	if Events:Query("CanUseJobSpawn", ply, job) == false then return false end

	local spawn = self:PickSpawn(ply, job)
	if not spawn then return false end

	ply:SetPos(spawn.position + SPAWN_LIFT)
	ply:SetEyeAngles(Angle(0, spawn.yaw, 0))
	Events:Emit("PlayerUsedJobSpawn", ply, job, spawn)

	return true
end

function Jobs:LoadSpawns()
	Database:Select(TABLE_NAME, {where = {map = game.GetMap()}}, function(rows)
		local spawns = {}

		for _, row in ipairs(rows) do
			local list = spawns[row.job] or {}

			list[#list + 1] = {position = Vector(row.pos_x, row.pos_y, row.pos_z), yaw = row.yaw}
			spawns[row.job] = list
		end

		self.spawns = spawns
	end)
end

MODULE:Hook("PlayerSpawn", "use-job-spawn", function(ply)
	Jobs:UseSpawn(ply)
end)

MODULE:On("DatabaseReady", "load-job-spawns", function()
	Jobs:LoadSpawns()
end)

if Database:IsReady() then
	Jobs:LoadSpawns()
end

MODULE:Command("setspawn", {
	description = "Make a job spawn where you are standing, replacing its other spawns.",
	permission = "jobs.spawns",
	playerOnly = true,
	audit = true,
	args = {{name = "job", type = "job"}},
	run = function(ply, args)
		Jobs:SetSpawn(args.job.id, ply:GetPos(), ply:EyeAngles().yaw)
		Commands:Reply(ply, "success", "jobs.spawn_set", args.job.name)
	end,
})

MODULE:Command("addspawn", {
	description = "Add another spawn for a job where you are standing.",
	permission = "jobs.spawns",
	playerOnly = true,
	audit = true,
	args = {{name = "job", type = "job"}},
	run = function(ply, args)
		local count = Jobs:AddSpawn(args.job.id, ply:GetPos(), ply:EyeAngles().yaw)

		Commands:Reply(ply, "success", "jobs.spawn_added", count, args.job.name)
	end,
})

MODULE:Command("removespawn", {
	description = "Remove every spawn of a job on this map.",
	permission = "jobs.spawns",
	audit = true,
	args = {{name = "job", type = "job"}},
	run = function(ply, args)
		Jobs:ClearSpawns(args.job.id)
		Commands:Reply(ply, "success", "jobs.spawns_removed", args.job.name)
	end,
})
