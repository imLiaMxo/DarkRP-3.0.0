local Legacy = DarkRP.Legacy

Legacy.demoteGroups = Legacy.demoteGroups or {}

local function teamSet(...)
	local set = {}

	for _, teamIndex in ipairs({...}) do
		set[teamIndex] = true
	end

	return set
end

local function memberOf(set)
	return function(ply) return set[ply:Team()] == true end
end

function Legacy:CreateDoorGroup(name, ...)
	local property = self:Service("Property")
	local set = teamSet(...)

	RPExtraTeamDoors[name] = {...}

	if not property then return end

	property:RegisterGroup(self:Slug(name), {name = name, isMember = memberOf(set)})
end

function Legacy:CreateGroupChat(first, ...)
	local chat = self:Service("Chat")
	if not chat then return end

	self.groupChats = (self.groupChats or 0) + 1

	local isMember = isfunction(first) and first or memberOf(teamSet(first, ...))

	chat:RegisterGroup("legacy_" .. self.groupChats, {name = "Group", isMember = isMember})
end

function DarkRP.createEntityGroup(name, ...)
	Legacy:Deprecated("DarkRP.createEntityGroup", "DarkRP.Property:RegisterGroup")
	Legacy:CreateDoorGroup(name, ...)
end

function AddDoorGroup(name, ...)
	Legacy:Deprecated("AddDoorGroup", "DarkRP.Property:RegisterGroup")
	Legacy:CreateDoorGroup(name, ...)
end

function DarkRP.createGroupChat(...)
	Legacy:Deprecated("DarkRP.createGroupChat", "DarkRP.Chat:RegisterGroup")
	Legacy:CreateGroupChat(...)
end

function DarkRP.createDemoteGroup(name, teams)
	Legacy:Deprecated("DarkRP.createDemoteGroup", "DarkRP.Jobs")
	Legacy.demoteGroups[name] = teams
end

function DarkRP.addHitmanTeam(teamIndex)
	local jobs = Legacy:Service("Jobs")
	local job = jobs and jobs:GetByTeam(teamIndex)

	Legacy:Deprecated("DarkRP.addHitmanTeam", "the hitman job flag")

	if job then
		job.flags.hitman = true
	end
end

local function jobIds(teams)
	local jobs = Legacy:Service("Jobs")
	local ids = {}

	for _, teamIndex in ipairs(istable(teams) and teams or {teams}) do
		local job = jobs and jobs:GetByTeam(teamIndex)

		if job then
			ids[#ids + 1] = job.id
		end
	end

	return ids
end

function DarkRP.createAgenda(title, managers, listeners)
	local agendas = Legacy:Service("Agendas")

	Legacy:Deprecated("DarkRP.createAgenda", "DarkRP.Agendas:Register")

	if not agendas then return end

	agendas:Register(Legacy:Slug(title), {title = title, managers = jobIds(managers), listeners = jobIds(listeners)})
end

function DarkRP.removeAgenda(title)
	local agendas = Legacy:Service("Agendas")

	Legacy:Deprecated("DarkRP.removeAgenda", "DarkRP.Agendas:Remove")

	if agendas then
		agendas:Remove(Legacy:Slug(title))
	end
end

Legacy:Stub("removeGroupChat", "remove the group with DarkRP.Chat:RemoveGroup")
Legacy:Stub("removeEntityGroup", "door groups are registered with DarkRP.Property:RegisterGroup")
Legacy:Stub("removeDemoteGroup", "demote groups are not used")
