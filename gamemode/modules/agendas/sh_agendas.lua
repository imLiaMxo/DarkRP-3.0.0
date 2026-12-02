local MODULE = DarkRP.Modules:Get("agendas")
local Agendas = MODULE:Service("Agendas")

local Net = DarkRP.Net
local Events = DarkRP.Events
local Defaults = DarkRP.Defaults
local Jobs = DarkRP.Jobs
local MAX_TEXT = 480
local MAX_LINES = 8

Agendas.list = Agendas.list or {}
Agendas.byJob = Agendas.byJob or {}
Agendas.order = Agendas.order or {}
Agendas.MAX_TEXT = MAX_TEXT
Agendas.MAX_LINES = MAX_LINES

MODULE:Var("agenda", {codec = Net.String(MAX_TEXT), private = true, default = ""})

local function toSet(jobs)
	local set = {}

	for _, jobId in ipairs(istable(jobs) and jobs or {jobs}) do
		set[jobId] = true
	end

	return set
end

function Agendas:Rebuild()
	self.byJob = {}

	for _, id in ipairs(self.order) do
		local agenda = self.list[id]

		for jobId in pairs(agenda.listeners) do
			self.byJob[jobId] = agenda
		end

		for jobId in pairs(agenda.managers) do
			self.byJob[jobId] = agenda
		end
	end
end

function Agendas:Remove(id)
	local agenda = self.list[id]
	if not agenda then return false end

	self.list[id] = nil
	table.RemoveByValue(self.order, id)
	self:Rebuild()
	Events:Emit("AgendaRemoved", agenda)

	return true
end

function Agendas:Register(id, definition)
	if Defaults:IsDisabled("agendas", id) then return nil end

	local previous = self.list[id]

	self:Remove(id)
	definition.id = id
	definition.title = definition.title or id
	definition.managers = toSet(definition.managers)
	definition.listeners = toSet(definition.listeners)
	definition.text = previous and previous.text or ""
	self.list[id] = definition
	self.order[#self.order + 1] = id
	self:Rebuild()
	Events:Emit("AgendaRegistered", definition)

	return definition
end

function Agendas:Get(id)
	return self.list[id]
end

function Agendas:GetAll()
	local agendas = {}

	for _, agenda in SortedPairs(self.list) do
		agendas[#agendas + 1] = agenda
	end

	return agendas
end

function Agendas:OfJob(jobId)
	return self.byJob[jobId]
end

function Agendas:Of(ply)
	local job = Jobs:Of(ply)

	return job and self.byJob[job.id] or nil
end

function Agendas:IsManager(ply, agenda)
	local job = Jobs:Of(ply)

	return job ~= nil and agenda ~= nil and self.byJob[job.id] == agenda and agenda.managers[job.id] == true
end
