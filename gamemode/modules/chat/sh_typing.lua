local MODULE = DarkRP.Modules:Get("chat")
local Chat = DarkRP.Chat

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local MESSAGE_BURST = 8
local MESSAGE_REFILL = 4

MODULE:Var("typing", {codec = Net.Bool, default = false})

Net:Define("chat/typing", {
	to = "server",
	fields = {Net.Bool},
	burst = MESSAGE_BURST,
	refill = MESSAGE_REFILL,
})

function Chat:IsTyping(ply)
	return Vars:Get(ply, "typing") == true
end
