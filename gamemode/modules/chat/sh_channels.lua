local Chat = DarkRP.Chat

local COLOR_WHISPER = Color(170, 190, 215)
local COLOR_YELL = Color(255, 150, 90)
local COLOR_ACTION = Color(215, 190, 255)
local COLOR_OOC = Color(165, 200, 255)
local COLOR_LOOC = Color(140, 175, 215)
local COLOR_ADVERT = Color(255, 215, 90)
local COLOR_PM = Color(255, 150, 215)
local COLOR_RADIO = Color(110, 215, 150)
local COLOR_GROUP = Color(130, 215, 235)
local COLOR_BROADCAST = Color(255, 110, 110)
local COLOR_STAFF = Color(255, 95, 95)

Chat.shortcuts = {["//"] = "ooc", [".//"] = "looc"}

local function isStaff(ply)
	return DarkRP.Permissions:Has(ply, "chat.staff")
end

local function canBroadcast(ply)
	local jobs = DarkRP.Services:Get("Jobs")
	local mayor = jobs ~= nil and jobs:HasFlag(ply, "mayor") == true

	if mayor or DarkRP.Permissions:Has(ply, "chat.broadcast") then return true end

	return false, "chat.cannot_broadcast"
end

Chat:RegisterChannel("local", {
	name = "chat.channel.local",
	range = "chat.range.talk",
})

Chat:RegisterChannel("whisper", {
	name = "chat.channel.whisper",
	color = COLOR_WHISPER,
	textColor = COLOR_WHISPER,
	prefix = "chat.prefix.whisper",
	range = "chat.range.whisper",
	commands = {"w", "whisper"},
})

Chat:RegisterChannel("yell", {
	name = "chat.channel.yell",
	color = COLOR_YELL,
	textColor = COLOR_YELL,
	prefix = "chat.prefix.yell",
	range = "chat.range.yell",
	commands = {"y", "yell", "shout"},
})

Chat:RegisterChannel("me", {
	name = "chat.channel.me",
	color = COLOR_ACTION,
	style = "action",
	range = "chat.range.talk",
	commands = {"me"},
})

Chat:RegisterChannel("ooc", {
	name = "chat.channel.ooc",
	color = COLOR_OOC,
	prefix = "chat.prefix.ooc",
	tab = "ooc",
	enabled = "chat.ooc.enabled",
	cooldown = "chat.ooc.cooldown",
	preference = "chat.show.ooc",
	allowDead = true,
	commands = {"ooc"},
})

Chat:RegisterChannel("looc", {
	name = "chat.channel.looc",
	color = COLOR_LOOC,
	prefix = "chat.prefix.looc",
	tab = "ooc",
	range = "chat.range.talk",
	allowDead = true,
	commands = {"looc"},
})

Chat:RegisterChannel("advert", {
	name = "chat.channel.advert",
	color = COLOR_ADVERT,
	textColor = COLOR_ADVERT,
	prefix = "chat.prefix.advert",
	cost = "chat.advert.cost",
	cooldown = "chat.advert.cooldown",
	preference = "chat.show.advert",
	requiresAlive = true,
	audit = true,
	commands = {"advert", "ad"},
})

Chat:RegisterChannel("pm", {
	name = "chat.channel.pm",
	color = COLOR_PM,
	style = "direct",
	tab = "pm",
	inputCommands = {"pm", "msg", "tell", "reply", "re"},
	allowDead = true,
	canSpeak = function(ply, context)
		if not IsValid(context.target) then return false, "core.invalid_target" end
		if context.target == ply then return false, "chat.pm_self" end

		return true
	end,
	hears = function(listener, _, context)
		return listener == context.target
	end,
	sent = function(speaker, _, context)
		Chat:RememberPartner(speaker, context.target)
	end,
})

Chat:RegisterChannel("radio", {
	name = "chat.channel.radio",
	color = COLOR_RADIO,
	style = "labelled",
	prefix = "chat.prefix.radio",
	tab = "group",
	inputCommands = {"r", "radio"},
	requiresAlive = true,
	describe = function(label)
		return "chat.prefix.radio", Chat:RadioName(label), Chat:RadioColor(label)
	end,
	canSpeak = function(ply, context)
		if not context.label or context.label == "" then return false, "chat.radio_none" end
		if not Chat:IsRadioMember(ply, context.label) then return false, "chat.radio_not_member", context.label end

		return true
	end,
	hears = function(listener, _, context)
		return Chat:IsRadioMember(listener, context.label)
	end,
})

Chat:RegisterChannel("group", {
	name = "chat.channel.group",
	color = COLOR_GROUP,
	style = "labelled",
	prefix = "chat.prefix.group",
	tab = "group",
	inputCommands = {"g", "group"},
	describe = function(label)
		if label == "" then return "chat.prefix.team" end

		return "chat.prefix.group", Chat:GroupName(label), Chat:GroupColor(label)
	end,
	hears = function(listener, speaker, context)
		if context.label and context.label ~= "" then return Chat:IsGroupMember(listener, context.label) end

		return listener:Team() == speaker:Team()
	end,
})

Chat:RegisterChannel("broadcast", {
	name = "chat.channel.broadcast",
	color = COLOR_BROADCAST,
	textColor = COLOR_BROADCAST,
	prefix = "chat.prefix.broadcast",
	cooldown = "chat.broadcast.cooldown",
	requiresAlive = true,
	audit = true,
	canSpeak = canBroadcast,
	commands = {"broadcast"},
})

Chat:RegisterChannel("staff", {
	name = "chat.channel.staff",
	color = COLOR_STAFF,
	prefix = "chat.prefix.staff",
	tab = "staff",
	allowDead = true,
	audit = true,
	cooldown = function(ply)
		if isStaff(ply) then return 0 end

		return DarkRP.Config:Get("chat.staff.cooldown")
	end,
	hears = function(listener)
		return isStaff(listener)
	end,
	commands = {"a", "staff"},
})
