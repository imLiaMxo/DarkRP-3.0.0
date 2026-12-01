local MODULE = DarkRP.Modules:Get("chat")
local Chat = DarkRP.Chat

local Events = DarkRP.Events
local Vars = DarkRP.Vars
local Lang = DarkRP.Lang
local L = DarkRP.L
local team = team
local TEXT_COLOR = Color(235, 235, 235)
local MUTED_COLOR = Color(150, 157, 170)
local SYSTEM_COLOR = Color(120, 200, 255)
local TIMESTAMP_FORMAT = "%H:%M "
local TIMESTAMP_PREFERENCE = "chat.timestamps"
local MAX_HISTORY = 200
local NO_INDEX = 0

Chat.history = Chat.history or {}

local FORMATTERS = {}

local function preference(key, default)
	local preferences = DarkRP.Services:Get("Preferences")
	if not preferences then return default end

	local value = preferences:Get(key)
	if value == nil then return default end

	return value
end

local function append(parts, ...)
	for i = 1, select("#", ...) do
		parts[#parts + 1] = (select(i, ...))
	end
end

local function describeSpeaker(index)
	if index == NO_INDEX then return L("chat.console"), SYSTEM_COLOR end

	local speaker = Entity(index)

	if IsValid(speaker) and speaker:IsPlayer() then return speaker:Nick(), team.GetColor(speaker:Team()) end

	local store = Vars.values[index]

	return store and store.name or L("chat.unknown"), TEXT_COLOR
end

function FORMATTERS.say(parts, channel, message)
	if channel.prefix then
		append(parts, channel.color, L(channel.prefix))
	end

	append(parts, message.nameColor, message.name, TEXT_COLOR, ": ", channel.textColor or TEXT_COLOR, message.text)
end

function FORMATTERS.action(parts, channel, message)
	append(parts, channel.color, "* " .. message.name .. " " .. message.text)
end

function FORMATTERS.direct(parts, channel, message)
	local outgoing = message.speakerIndex == LocalPlayer():EntIndex()
	local phrase = outgoing and "chat.prefix.pm_to" or "chat.prefix.pm_from"
	local other = outgoing and describeSpeaker(message.targetIndex) or message.name

	append(parts, channel.color, L(phrase, other), TEXT_COLOR, message.text)
end

function FORMATTERS.labelled(parts, channel, message)
	local phrase, name, color = channel.describe(message.label)

	append(parts, color or channel.color, L(phrase, name), message.nameColor, message.name, TEXT_COLOR, ": ", message.text)
end

function Chat:Remember(message)
	local history = self.history

	history[#history + 1] = message

	if #history > MAX_HISTORY then
		table.remove(history, 1)
	end
end

function Chat:Display(channelId, speakerIndex, targetIndex, label, text)
	local channel = self.channels[channelId]
	if not channel then return end

	local own = speakerIndex == LocalPlayer():EntIndex()

	if channel.preference and not own and preference(channel.preference, true) == false then return end

	local name, nameColor = describeSpeaker(speakerIndex)

	local message = {
		channel = channelId,
		speakerIndex = speakerIndex,
		targetIndex = targetIndex,
		label = label,
		text = text,
		name = name,
		nameColor = nameColor,
		time = os.time(),
	}

	if Events:Query("ShouldDisplayChat", message) == false then return end

	local parts = {}

	if preference(TIMESTAMP_PREFERENCE, false) then
		append(parts, MUTED_COLOR, os.date(TIMESTAMP_FORMAT, message.time))
	end

	local formatter = FORMATTERS[channel.style] or FORMATTERS.say

	formatter(parts, channel, message)
	self:Remember(message)
	chat.AddText(unpack(parts))
	Events:Emit("ChatMessageDisplayed", message)
end

function Chat:DisplaySystem(text)
	chat.AddText(SYSTEM_COLOR, text)
	Events:Emit("ChatSystemDisplayed", text)
end

MODULE:Receive("chat/message", function(channelId, speakerIndex, targetIndex, label, text)
	Chat:Display(channelId, speakerIndex, targetIndex, label, text)
end)

MODULE:Receive("chat/system", function(isPhrase, text, arguments)
	Chat:DisplaySystem(isPhrase and Lang:Get(text, unpack(arguments)) or text)
end)
