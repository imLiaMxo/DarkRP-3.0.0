local Legacy = DarkRP.Legacy

local Currency = DarkRP.Currency
local Util = DarkRP.Util

Legacy.chatCommands = Legacy.chatCommands or {}

function DarkRP.formatMoney(amount)
	return Currency:FormatMajor(tonumber(amount) or 0)
end

function DarkRP.findPlayer(text)
	return (Util.FindPlayer(tostring(text or "")))
end

function DarkRP.findPlayers(text)
	local found = Util.FindPlayer(tostring(text or ""))

	return found and {found} or nil
end

function DarkRP.explodeArg(text)
	local arguments = {}

	for word in string.gmatch(text or "", "%S+") do
		arguments[#arguments + 1] = word
	end

	return arguments
end

function DarkRP.declareChatCommand(definition)
	Legacy:Deprecated("DarkRP.declareChatCommand", "MODULE:Command")
	Legacy.chatCommands[string.lower(definition.command)] = definition
end

function DarkRP.removeChatCommand(command)
	Legacy.chatCommands[string.lower(command)] = nil

	if DarkRP.Commands then
		DarkRP.Commands:Remove(string.lower(command))
	end
end

function DarkRP.getChatCommand(command)
	return Legacy.chatCommands[string.lower(command)]
end

function DarkRP.getChatCommands()
	return Legacy.chatCommands
end

function DarkRP.getLaws()
	local police = DarkRP.Services:Get("Police")

	return police and police:GetLaws() or {}
end

function DarkRP.error(message)
	error(message, 2)
end

function DarkRP.errorNoHalt(message)
	ErrorNoHaltWithStack(message)
end

function DarkRP.simplerrRun(callback, ...)
	return callback(...)
end

function DarkRP.stub()
end

function DarkRP.hookStub()
end

function DarkRP.getAgendas()
	return {}
end

function DarkRP.getFoodItems()
	return {}
end

function DarkRP.getHits()
	return {}
end
