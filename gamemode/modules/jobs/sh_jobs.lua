local MODULE = DarkRP.Modules:Get("jobs")
local Jobs = MODULE:Service("Jobs")

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Defaults = DarkRP.Defaults
local Lang = DarkRP.Lang
local Vars = DarkRP.Vars
local Util = DarkRP.Util
local DEFAULT_COLOR = Color(110, 190, 120)
local DEFAULT_MODEL = "models/player/group01/male_02.mdl"
local DEFAULT_CATEGORY = "citizens"
local DEFAULT_SORT = 100
local MODEL_BITS = 8

Jobs.jobs = Jobs.jobs or {}
Jobs.byTeam = Jobs.byTeam or {}
Jobs.byCommand = Jobs.byCommand or {}
Jobs.categories = Jobs.categories or {}
Jobs.teamCount = Jobs.teamCount or 0
Jobs.MAX_MODELS = 2 ^ MODEL_BITS - 1

MODULE:Var("salary", {codec = Net.Money, private = true, default = 0})
MODULE:Var("license", {codec = Net.Bool, default = false})

MODULE:Permission("jobs.playtime.bypass", {
	description = "Join jobs without the playtime they require.",
	default = "admin",
})

MODULE:Permission("jobs.spawns", {
	description = "Set where each job spawns on the map.",
	default = "superadmin",
})

MODULE:Permission("jobs.manage", {
	description = "Force players into jobs and ban or unban them from jobs.",
	default = "admin",
})

Net:Define("jobs/request", {
	to = "server",
	sequenced = true,
	fields = {Net.Id},
	burst = 3,
	refill = 0.5,
})

Net:Define("jobs/model", {
	to = "server",
	sequenced = true,
	fields = {Net.Id, Net.UInt(MODEL_BITS)},
	burst = 4,
	refill = 1,
})

local function categoryOrder(left, right)
	if left.sortOrder ~= right.sortOrder then return left.sortOrder < right.sortOrder end

	return left.id < right.id
end

local function jobOrder(left, right)
	local leftCategory, rightCategory = Jobs.categories[left.category], Jobs.categories[right.category]

	if leftCategory ~= rightCategory then return categoryOrder(leftCategory, rightCategory) end
	if left.sortOrder ~= right.sortOrder then return left.sortOrder < right.sortOrder end

	return left.team < right.team
end

local function asList(value)
	if value == nil then return {} end
	if istable(value) then return value end

	return {value}
end

function Jobs:RegisterCategory(id, definition)
	definition = definition or {}
	definition.id = id
	definition.name = definition.name or id
	definition.color = definition.color or DEFAULT_COLOR
	definition.sortOrder = definition.sortOrder or DEFAULT_SORT
	self.categories[id] = definition
	self.sorted = nil

	return definition
end

function Jobs:CategoryName(category)
	local name = category.name

	return Lang:Has(name) and Lang:Get(name) or name
end

function Jobs:GetCategory(id)
	return self.categories[id]
end

function Jobs:GetCategories()
	local list = {}

	for _, category in pairs(self.categories) do
		list[#list + 1] = category
	end

	table.sort(list, categoryOrder)

	return list
end

function Jobs:Commands(job)
	local commands = {job.command}

	for _, alias in ipairs(job.aliases) do
		commands[#commands + 1] = string.lower(alias)
	end

	return commands
end

function Jobs:Register(id, definition)
	if Defaults:IsDisabled("jobs", id) then return nil end

	local existing = self.jobs[id]
	local job = definition

	if existing then
		self:Unindex(existing)
	else
		self.teamCount = self.teamCount + 1
	end

	job.id = id
	job.team = existing and existing.team or self.teamCount
	job.name = job.name or id
	job.description = job.description or ""
	job.color = job.color or DEFAULT_COLOR
	job.models = asList(job.models)
	job.weapons = asList(job.weapons)
	job.aliases = asList(job.aliases)
	job.command = string.lower(job.command or id)
	job.max = job.max or 0
	job.salary = job.salary or 0
	job.category = job.category or DEFAULT_CATEGORY
	job.sortOrder = job.sortOrder or DEFAULT_SORT
	job.flags = job.flags or {}
	job.radio = asList(job.radio)
	job.playtime = job.playtime and Util.ParseDuration(job.playtime) or nil

	if #job.models == 0 then
		job.models[1] = DEFAULT_MODEL
	end

	if not self.categories[job.category] then
		self:RegisterCategory(job.category)
	end

	self.jobs[id] = job
	self.byTeam[job.team] = job

	for _, command in ipairs(self:Commands(job)) do
		self.byCommand[command] = job
	end

	self.sorted = nil
	team.SetUp(job.team, job.name, job.color)
	Net:Intern(id)
	Events:Emit("JobRegistered", job)

	return job
end

function Jobs:Unindex(job)
	self.byTeam[job.team] = nil

	for _, command in ipairs(self:Commands(job)) do
		if self.byCommand[command] == job then
			self.byCommand[command] = nil
		end
	end

	self.sorted = nil
end

function Jobs:Remove(id)
	local job = self.jobs[id]
	if not job then return false end

	self:Unindex(job)
	self.jobs[id] = nil
	Events:Emit("JobRemoved", job)

	return true
end

function Jobs:Get(id)
	return self.jobs[id]
end

function Jobs:GetByTeam(teamIndex)
	return self.byTeam[teamIndex]
end

function Jobs:GetAll()
	if self.sorted then return self.sorted end

	local list = {}

	for _, job in pairs(self.jobs) do
		list[#list + 1] = job
	end

	table.sort(list, jobOrder)
	self.sorted = list

	return list
end

function Jobs:MissingPlaytime(ply, job)
	if not job.playtime or job.playtime <= 0 then return 0 end

	return math.max(job.playtime - DarkRP.PlayerData:GetPlaytime(ply), 0)
end

function Jobs:GetDefault()
	local job = self.jobs[Config:Get("jobs.default")]
	if job then return job end

	return self:GetAll()[1]
end

function Jobs:Of(ply)
	return self.byTeam[ply:Team()] or self:GetDefault()
end

function Jobs:HasFlag(ply, flag)
	local job = self:Of(ply)

	return job ~= nil and job.flags[flag] == true
end

function Jobs:Count(id)
	local job = self.jobs[id]
	if not job then return 0 end

	return team.NumPlayers(job.team)
end

function Jobs:Limit(job)
	local max = job.max

	if max <= 0 then return 0 end
	if max >= 1 then return math.floor(max) end

	return math.max(math.ceil(player.GetCount() * max), 1)
end

function Jobs:IsFull(job)
	local limit = self:Limit(job)

	return limit > 0 and self:Count(job.id) >= limit
end

function Jobs:Find(text)
	local needle = string.lower(string.Trim(text))
	local job = self.jobs[needle] or self.byCommand[needle]
	if job then return job end

	for _, candidate in pairs(self.jobs) do
		if string.lower(candidate.name) == needle then return candidate end
	end
end

function Jobs:HasLicense(ply)
	return Vars:Get(ply, "license") == true
end

function Jobs:WithFlag(flag)
	local holders = {}

	for _, ply in player.Iterator() do
		if self:HasFlag(ply, flag) then
			holders[#holders + 1] = ply
		end
	end

	return holders
end
