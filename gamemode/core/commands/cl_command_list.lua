local CommandList = DarkRP.CommandList or {}

DarkRP.CommandList = CommandList

local Net = DarkRP.Net
local Events = DarkRP.Events

CommandList.entries = CommandList.entries or {}

function CommandList:Request()
	Net:SendToServer("core/commands-request")
end

function CommandList:Get()
	return self.entries
end

Net:Receive("core/commands", function(entries)
	CommandList.entries = entries
	Events:Emit("CommandsReceived", entries)
end)
