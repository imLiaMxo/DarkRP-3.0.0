local MODULE = DarkRP.Modules:Get("chat")
local Chat = DarkRP.Chat

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local Util = DarkRP.Util
local CONTROL_PATTERN = "%c"
local SPACE_RUN_PATTERN = "%s+"

local INVISIBLE_PATTERNS = {
	"\194\160",
	"\225\154\128",
	"\226\128[\128-\143]",
	"\226\128[\168-\175]",
	"\226\129[\159-\175]",
	"\226\160\128",
	"\227\128\128",
	"\227\133\164",
	"\239\187\191",
}
local FIRST_LEAD_BYTE = 192
local LAST_LEAD_BYTE = 247
local FIRST_CONTINUATION_BYTE = 128
local LAST_CONTINUATION_BYTE = 191
local FOUR_BYTE_LEAD = 240
local THREE_BYTE_LEAD = 224

local PARTIAL_TAIL_PATTERN = table.concat({
	"[", string.char(FIRST_LEAD_BYTE), "-", string.char(LAST_LEAD_BYTE), "]",
	"[", string.char(FIRST_CONTINUATION_BYTE), "-", string.char(LAST_CONTINUATION_BYTE), "]*",
	"$",
})
local CONSOLE_NAME = "Console"
local NO_INDEX = 0
local NO_FLAGS = 0
local EMPTY = {}

Chat.cooldowns = Chat.cooldowns or {}
Chat.partners = Chat.partners or setmetatable({}, {__mode = "k"})

local function indexOf(entity)
	return IsValid(entity) and entity:EntIndex() or NO_INDEX
end

local function stringify(arguments)
	local strings = {}

	for i = 1, math.min(#arguments, Chat.MAX_ARGUMENTS) do
		strings[i] = tostring(arguments[i])
	end

	return strings
end

local function sequenceLength(lead)
	if lead >= FOUR_BYTE_LEAD then return 4 end
	if lead >= THREE_BYTE_LEAD then return 3 end

	return 2
end

local function dropPartialCharacter(text)
	local start = string.find(text, PARTIAL_TAIL_PATTERN)
	if not start then return text end

	local complete = #text - start + 1 >= sequenceLength(string.byte(text, start))
	if complete then return text end

	return string.sub(text, 1, start - 1)
end

function Chat:Sanitize(text)
	if not isstring(text) then return "" end

	local cleaned = string.gsub(Util.CleanUtf8(text), CONTROL_PATTERN, " ")
	local limit = math.min(Config:Get("chat.maxLength"), self.MAX_TEXT_LENGTH)

	for _, pattern in ipairs(INVISIBLE_PATTERNS) do
		cleaned = string.gsub(cleaned, pattern, " ")
	end

	cleaned = string.Trim((string.gsub(cleaned, SPACE_RUN_PATTERN, " ")))

	if #cleaned > limit then
		cleaned = string.Trim(dropPartialCharacter(string.sub(cleaned, 1, limit)))
	end

	return cleaned
end

function Chat:CooldownOf(channel)
	local tracker = self.cooldowns[channel.id]

	if not tracker then
		tracker = Util.Cooldown(0)
		self.cooldowns[channel.id] = tracker
	end

	return tracker
end

function Chat:BypassesLimits(ply)
	return Permissions:Has(ply, "chat.bypass_limits")
end

function Chat:CooldownRemaining(ply, channel)
	if not channel.cooldown or self:BypassesLimits(ply) then return 0 end

	return self:CooldownOf(channel):Remaining(ply)
end

function Chat:StartCooldown(ply, channel)
	local duration = self:Resolve(channel.cooldown, ply) or 0
	if duration <= 0 then return end

	self:CooldownOf(channel):Try(ply, duration)
end

function Chat:LifeDenial(ply, channel)
	if ply:Alive() or channel.allowDead then return end
	if channel.requiresAlive or not Config:Get("chat.deadCanTalk") then return "chat.dead" end
end

function Chat:Denial(ply, channel, text, context)
	if channel.enabled and not self:Resolve(channel.enabled) then return "chat.channel_disabled" end
	if channel.permission and not Permissions:Has(ply, channel.permission) then return "core.no_permission" end

	local lifeDenial = self:LifeDenial(ply, channel)
	if lifeDenial then return lifeDenial end

	if channel.canSpeak then
		local allowed, reason, detail = channel.canSpeak(ply, context)
		if not allowed then return reason or "core.no_permission", detail end
	end

	local permitted, why = Events:Query("CanPlayerChat", ply, channel.id, text)
	if permitted == false then return why or "core.no_permission" end

	local remaining = self:CooldownRemaining(ply, channel)
	if remaining > 0 then return "chat.cooldown", Util.FormatDuration(math.ceil(remaining)) end
end

function Chat:Charge(ply, channel)
	local cost = self:Resolve(channel.cost, ply) or 0
	local economy = DarkRP.Services:Get("Economy")

	if cost <= 0 or not economy then return end

	local ok, problem = economy:Purchase(ply, cost, {
		reason = "chat_" .. channel.id,
		source = "chat",
		actor = ply,
	})

	if not ok then return problem or "core.failed" end
end

function Chat:PrefersToSee(listener, channel)
	if not channel.preference then return true end

	local preferences = DarkRP.Services:Get("Preferences")
	if not preferences then return true end

	return preferences:Get(listener, channel.preference) ~= false
end

function Chat:CanHear(listener, speaker, channelId, context)
	local channel = self.channels[channelId]

	if not channel then return false end
	if listener == speaker then return true end
	if not self:PrefersToSee(listener, channel) then return false end
	if not IsValid(speaker) then return true end
	if channel.hears and not channel.hears(listener, speaker, context or EMPTY) then return false end

	local range = self:RangeOf(channel)
	local outOfRange = range and listener:GetPos():DistToSqr(speaker:GetPos()) > range * range

	if outOfRange then return false end

	return Events:Query("CanPlayerHearChat", listener, speaker, channelId) ~= false
end

function Chat:RecipientsOf(speaker, channel, context)
	if channel.recipients then return channel.recipients(speaker, context) end

	local recipients = {}

	for _, listener in player.Iterator() do
		if self:CanHear(listener, speaker, channel.id, context) then
			recipients[#recipients + 1] = listener
		end
	end

	return recipients
end

function Chat:Record(channel, speaker, text)
	if Config:Get("chat.console") then
		MsgN("[", channel.id, "] ", IsValid(speaker) and speaker:Nick() or CONSOLE_NAME, ": ", text)
	end

	if not channel.audit then return end

	Events:Emit("Audit", "chat", channel.id, {actor = speaker, data = {text = text}})
end

function Chat:FlagsOf(speaker, text)
	if not string.find(string.lower(text), self.EVERYONE, 1, true) then return NO_FLAGS end
	if IsValid(speaker) and not Permissions:Has(speaker, "chat.mention_everyone") then return NO_FLAGS end

	return self.FLAG_EVERYONE
end

function Chat:Deliver(channel, speaker, text, context)
	local recipients = self:RecipientsOf(speaker, channel, context)

	if #recipients > 0 then
		local flags = self:FlagsOf(speaker, text)

		Net:Send("chat/message", recipients, channel.id, indexOf(speaker), indexOf(context.target), context.label or "", text, flags)
	end

	if channel.sent then
		channel.sent(speaker, text, context)
	end

	self:Record(channel, speaker, text)
	Events:Emit("PlayerChatted", speaker, channel.id, text, recipients, context)

	return true, nil, recipients
end

function Chat:TrySpeak(ply, channelId, text, context)
	local channel = self.channels[channelId]
	if not channel then return false, "chat.unknown_channel" end

	local cleaned = self:Sanitize(text)
	if cleaned == "" then return false end

	local flooding, wait = self:CheckFlood(ply, cleaned)
	if flooding then return false, flooding, wait end

	local denial, detail = self:Denial(ply, channel, cleaned, context)
	if denial then return false, denial, detail end

	local filtered = Events:Reduce("FilterChatText", cleaned, ply, channelId)
	if not isstring(filtered) or filtered == "" then return false end

	local unpaid = self:Charge(ply, channel)
	if unpaid then return false, unpaid end

	self:StartCooldown(ply, channel)

	return self:Deliver(channel, ply, filtered, context)
end

function Chat:Speak(ply, channelId, text, context)
	local ok, problem, detail = self:TrySpeak(ply, channelId, text, context or {})

	if not ok and problem then
		Commands:Reply(ply, "error", problem, detail)
	end

	return ok, problem
end

function Chat:Send(channelId, speaker, text, context)
	local channel = self.channels[channelId]
	if not channel then return false, "chat.unknown_channel" end

	local cleaned = self:Sanitize(text)
	if cleaned == "" then return false end

	return self:Deliver(channel, speaker, cleaned, context or {})
end

function Chat:System(target, phrase, ...)
	local arguments = stringify({...})

	if target == nil then
		Net:Broadcast("chat/system", true, phrase, arguments)

		return
	end

	Net:Send("chat/system", target, true, phrase, arguments)
end

function Chat:SystemText(target, text)
	if target == nil then
		Net:Broadcast("chat/system", false, text, EMPTY)

		return
	end

	Net:Send("chat/system", target, false, text, EMPTY)
end

function Chat:RememberPartner(speaker, target)
	if not IsValid(speaker) or not IsValid(target) then return end

	self.partners[speaker] = target
	self.partners[target] = speaker
end

function Chat:GetPartner(ply)
	local partner = self.partners[ply]

	return IsValid(partner) and partner or nil
end

function Chat:SpeakGroup(ply, text)
	return self:Speak(ply, "group", text, {label = self:PrimaryGroup(ply) or ""})
end

function Chat:Say(ply, text, teamOnly)
	local cleaned = self:Sanitize(text)
	if cleaned == "" then return end

	local replacement = hook.Run("PlayerSay", ply, cleaned, teamOnly)
	if not isstring(replacement) or replacement == "" then return end

	if teamOnly then
		self:SpeakGroup(ply, replacement)
	else
		self:Speak(ply, "local", replacement)
	end
end

MODULE:Receive("chat/say", function(ply, text, teamOnly)
	Chat:Say(ply, text, teamOnly)
end)

MODULE:On("PlayerChat", "route-speech", function(ply, text, teamOnly)
	if teamOnly then
		Chat:SpeakGroup(ply, text)
	else
		Chat:Speak(ply, "local", text)
	end

	return ""
end)
