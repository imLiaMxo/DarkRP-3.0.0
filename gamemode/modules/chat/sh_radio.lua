local Chat = DarkRP.Chat

local L = DarkRP.L
local EMPTY = {}

Chat.radios = Chat.radios or {}
Chat.radioOrder = Chat.radioOrder or {}
Chat.groups = Chat.groups or {}
Chat.groupOrder = Chat.groupOrder or {}

local function jobOf(ply)
	local jobs = DarkRP.Services:Get("Jobs")

	return jobs and jobs:Of(ply)
end

local function hasJobFlag(ply, flag)
	local jobs = DarkRP.Services:Get("Jobs")

	return jobs ~= nil and jobs:HasFlag(ply, flag) == true
end

local function capitalise(id)
	return string.upper(string.sub(id, 1, 1)) .. string.sub(id, 2)
end

local function register(registry, order, id, definition)
	definition.id = id

	if not registry[id] then
		order[#order + 1] = id
	end

	registry[id] = definition

	return definition
end

function Chat:RegisterRadio(id, definition)
	return register(self.radios, self.radioOrder, id, definition)
end

function Chat:RemoveRadio(id)
	self.radios[id] = nil
	table.RemoveByValue(self.radioOrder, id)
end

function Chat:RegisterGroup(id, definition)
	return register(self.groups, self.groupOrder, id, definition)
end

function Chat:RemoveGroup(id)
	self.groups[id] = nil
	table.RemoveByValue(self.groupOrder, id)
end

function Chat:IsRadioMember(ply, id)
	local job = jobOf(ply)

	for _, channel in ipairs(job and job.radio or EMPTY) do
		if channel == id then return true end
	end

	local radio = self.radios[id]

	return radio ~= nil and radio.isMember ~= nil and radio.isMember(ply) == true
end

function Chat:RadioChannelsOf(ply)
	local channels, seen = {}, {}
	local job = jobOf(ply)

	for _, id in ipairs(job and job.radio or EMPTY) do
		if not seen[id] then
			seen[id] = true
			channels[#channels + 1] = id
		end
	end

	for _, id in ipairs(self.radioOrder) do
		local radio = self.radios[id]

		if not seen[id] and radio.isMember and radio.isMember(ply) then
			seen[id] = true
			channels[#channels + 1] = id
		end
	end

	return channels
end

function Chat:PrimaryRadio(ply)
	return self:RadioChannelsOf(ply)[1]
end

function Chat:FindRadio(ply, text)
	local wanted = string.lower(text)

	for _, id in ipairs(self:RadioChannelsOf(ply)) do
		if string.lower(id) == wanted then return id end
	end
end

function Chat:RadioName(id)
	local radio = self.radios[id]
	if radio and radio.name then return L(radio.name) end

	return capitalise(id)
end

function Chat:RadioColor(id)
	local radio = self.radios[id]

	return radio and radio.color
end

function Chat:IsGroupMember(ply, id)
	local group = self.groups[id]

	return group ~= nil and group.isMember(ply) == true
end

function Chat:PrimaryGroup(ply)
	for _, id in ipairs(self.groupOrder) do
		if self.groups[id].isMember(ply) then return id end
	end
end

function Chat:GroupName(id)
	local group = self.groups[id]
	if group and group.name then return L(group.name) end

	return capitalise(id)
end

function Chat:GroupColor(id)
	local group = self.groups[id]

	return group and group.color
end

Chat:RegisterGroup("government", {
	name = "chat.group.government",
	isMember = function(ply)
		return hasJobFlag(ply, "government") or hasJobFlag(ply, "police") or hasJobFlag(ply, "mayor")
	end,
})

Chat:RegisterGroup("criminals", {
	name = "chat.group.criminals",
	isMember = function(ply)
		return hasJobFlag(ply, "criminal")
	end,
})
