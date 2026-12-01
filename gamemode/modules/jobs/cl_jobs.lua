local Jobs = DarkRP.Jobs

local Net = DarkRP.Net

Jobs.modelChoices = Jobs.modelChoices or {}

function Jobs:RequestJob(id)
	return Net:SendToServer("jobs/request", id)
end

function Jobs:RequestModel(id, index)
	local job = self.jobs[id]
	if not job or not job.models[index] then return false end

	self.modelChoices[id] = index

	return Net:SendToServer("jobs/model", id, index)
end

function Jobs:NextModel(id)
	local job = self.jobs[id]
	if not job then return false end

	local current = self.modelChoices[id] or 1

	return self:RequestModel(id, current % #job.models + 1)
end
