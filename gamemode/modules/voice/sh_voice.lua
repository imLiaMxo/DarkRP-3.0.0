local MODULE = DarkRP.Modules:Get("voice")
local Voice = MODULE:Service("Voice")

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local Config = DarkRP.Config
local MODE_BITS = 2
local DEFAULT_MODE = 2
local EMPTY = {}

Voice.MODES = {
	{id = "whisper", name = "voice.mode.whisper", range = "voice.range.whisper"},
	{id = "talk", name = "voice.mode.talk", range = "voice.range.talk"},
	{id = "shout", name = "voice.mode.shout", range = "voice.range.shout"},
}

Voice.DEFAULT_MODE = DEFAULT_MODE

MODULE:Var("voiceMode", {codec = Net.UInt(MODE_BITS), default = DEFAULT_MODE})
MODULE:Var("voiceRadio", {codec = Net.Bool, default = false})

Net:Define("voice/radio", {
	to = "server",
	sequenced = true,
	fields = {Net.Bool},
	burst = 6,
	refill = 3,
})

function Voice:GetModeIndex(ply)
	local index = Vars:Get(ply, "voiceMode")

	return self.MODES[index] and index or DEFAULT_MODE
end

function Voice:GetMode(ply)
	return self.MODES[self:GetModeIndex(ply)]
end

function Voice:FindMode(id)
	local wanted = string.lower(id)

	for index, mode in ipairs(self.MODES) do
		if mode.id == wanted then return index end
	end
end

function Voice:GetRange(ply)
	return Config:Get(self:GetMode(ply).range)
end

function Voice:IsOnRadio(ply)
	return Vars:Get(ply, "voiceRadio") == true
end

function Voice:RadioChannelsOf(ply)
	local chat = DarkRP.Services:Get("Chat")
	if chat then return chat:RadioChannelsOf(ply) end

	local jobs = DarkRP.Services:Get("Jobs")
	local job = jobs and jobs:Of(ply)

	return job and job.radio or EMPTY
end

function Voice:SharesRadio(first, second)
	local theirs = {}

	for _, id in ipairs(self:RadioChannelsOf(second)) do
		theirs[id] = true
	end

	for _, id in ipairs(self:RadioChannelsOf(first)) do
		if theirs[id] then return true end
	end

	return false
end
