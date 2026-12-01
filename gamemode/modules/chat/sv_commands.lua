local MODULE = DarkRP.Modules:Get("chat")
local Chat = DarkRP.Chat

local Commands = DarkRP.Commands
local L = DarkRP.L
local NO_COOLDOWN = 0
local TEXT_ARGUMENT = {name = "message", type = "text"}

local function registerChannelCommand(channel)
	if not channel.commands then return end

	local aliases = {}

	for i = 2, #channel.commands do
		aliases[#aliases + 1] = channel.commands[i]
	end

	MODULE:Command(channel.commands[1], {
		aliases = aliases,
		description = L("chat.command.speak", L(channel.name or channel.id)),
		playerOnly = true,
		cooldown = NO_COOLDOWN,
		args = {TEXT_ARGUMENT},
		run = function(ply, args)
			Chat:Speak(ply, channel.id, args.message)
		end,
	})
end

function Chat:OnChannelRegistered(channel)
	registerChannelCommand(channel)
end

for _, channel in ipairs(Chat:GetChannels()) do
	registerChannelCommand(channel)
end

for prefix, channelId in pairs(Chat.shortcuts) do
	Commands:Shortcut(prefix, channelId)
end

MODULE:Command("pm", {
	aliases = {"msg", "tell"},
	description = L("chat.command.pm"),
	playerOnly = true,
	cooldown = NO_COOLDOWN,
	args = {{name = "target", type = "player"}, TEXT_ARGUMENT},
	run = function(ply, args)
		Chat:Speak(ply, "pm", args.message, {target = args.target})
	end,
})

MODULE:Command("reply", {
	aliases = {"re"},
	description = L("chat.command.reply"),
	playerOnly = true,
	cooldown = NO_COOLDOWN,
	args = {TEXT_ARGUMENT},
	run = function(ply, args)
		local partner = Chat:GetPartner(ply)

		if not partner then
			Commands:Reply(ply, "error", "chat.no_reply")

			return
		end

		Chat:Speak(ply, "pm", args.message, {target = partner})
	end,
})

MODULE:Command("r", {
	description = L("chat.command.speak", L("chat.channel.radio")),
	playerOnly = true,
	cooldown = NO_COOLDOWN,
	args = {TEXT_ARGUMENT},
	run = function(ply, args)
		Chat:Speak(ply, "radio", args.message, {label = Chat:PrimaryRadio(ply)})
	end,
})

MODULE:Command("radio", {
	description = L("chat.command.radio"),
	playerOnly = true,
	cooldown = NO_COOLDOWN,
	args = {{name = "channel", type = "string"}, TEXT_ARGUMENT},
	run = function(ply, args)
		local label = Chat:FindRadio(ply, args.channel)

		if not label then
			Commands:Reply(ply, "error", "chat.radio_not_member", args.channel)

			return
		end

		Chat:Speak(ply, "radio", args.message, {label = label})
	end,
})

MODULE:Command("channels", {
	description = L("chat.command.channels"),
	playerOnly = true,
	run = function(ply)
		local names = {}

		for i, id in ipairs(Chat:RadioChannelsOf(ply)) do
			names[i] = id
		end

		if #names == 0 then
			Commands:Reply(ply, "error", "chat.radio_none")

			return
		end

		Commands:Reply(ply, "info", "chat.radio_list", table.concat(names, ", "))
	end,
})

MODULE:Command("g", {
	aliases = {"group"},
	description = L("chat.command.speak", L("chat.channel.group")),
	playerOnly = true,
	cooldown = NO_COOLDOWN,
	args = {TEXT_ARGUMENT},
	run = function(ply, args)
		Chat:SpeakGroup(ply, args.message)
	end,
})

MODULE:OnUnload(function()
	Chat.OnChannelRegistered = nil

	for prefix in pairs(Chat.shortcuts) do
		Commands:RemoveShortcut(prefix)
	end
end)
