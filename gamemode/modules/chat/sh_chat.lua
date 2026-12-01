local MODULE = DarkRP.Modules:Get("chat")
local Chat = MODULE:Service("Chat")

local Net = DarkRP.Net
local Config = DarkRP.Config
local MAX_TEXT_LENGTH = 512
local LABEL_LENGTH = 32
local SYSTEM_LENGTH = 384
local ARGUMENT_LENGTH = 128
local MAX_ARGUMENTS = 8
local DEFAULT_COLOR = Color(235, 235, 235)
local DEFAULT_STYLE = "say"

Chat.channels = Chat.channels or {}
Chat.channelOrder = Chat.channelOrder or {}
Chat.MAX_TEXT_LENGTH = MAX_TEXT_LENGTH
Chat.LABEL_LENGTH = LABEL_LENGTH
Chat.MAX_ARGUMENTS = MAX_ARGUMENTS

MODULE:Permission("chat.staff", {
	description = "Read and answer the staff channel.",
	default = "moderator",
})

MODULE:Permission("chat.broadcast", {
	description = "Send server-wide broadcasts without being the mayor.",
	default = "admin",
})

MODULE:Permission("chat.bypass_limits", {
	description = "Ignore chat cooldowns and flood protection.",
	default = "admin",
})

Net:Define("chat/message", {
	fields = {
		Net.Id,
		Net.PlayerIndex,
		Net.PlayerIndex,
		Net.String(LABEL_LENGTH),
		Net.String(MAX_TEXT_LENGTH),
	},
})

Net:Define("chat/system", {
	fields = {
		Net.Bool,
		Net.String(SYSTEM_LENGTH),
		Net.Array(Net.String(ARGUMENT_LENGTH), MAX_ARGUMENTS),
	},
})

function Chat:RegisterChannel(id, definition)
	definition.id = id
	definition.color = definition.color or DEFAULT_COLOR
	definition.style = definition.style or DEFAULT_STYLE

	if not self.channels[id] then
		self.channelOrder[#self.channelOrder + 1] = id
	end

	self.channels[id] = definition
	Net:Intern(id)

	if self.OnChannelRegistered then
		self:OnChannelRegistered(definition)
	end

	return definition
end

function Chat:GetChannel(id)
	return self.channels[id]
end

function Chat:GetChannels()
	local list = {}

	for _, id in ipairs(self.channelOrder) do
		list[#list + 1] = self.channels[id]
	end

	return list
end

function Chat:Resolve(value, ply)
	if isfunction(value) then return value(ply) end
	if isstring(value) then return Config:Get(value) end

	return value
end

function Chat:RangeOf(channel)
	return self:Resolve(channel.range)
end
