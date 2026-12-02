local MODULE = DarkRP.Modules:Get("chat")
local Chat = DarkRP.Chat

local Vars = DarkRP.Vars
local Config = DarkRP.Config
local Events = DarkRP.Events

function Chat:SetTyping(ply, typing)
	typing = typing == true and Config:Get("chat.typingIndicator") == true and ply:Alive()

	if self:IsTyping(ply) == typing then return end

	Vars:Set(ply, "typing", typing)
	Events:Emit("PlayerTypingChanged", ply, typing)
end

MODULE:Receive("chat/typing", function(ply, typing)
	Chat:SetTyping(ply, typing)
end)

MODULE:Hook("PostPlayerDeath", "stop-typing", function(ply)
	Chat:SetTyping(ply, false)
end)

Config:Watch("chat.typingIndicator", "chat/typing", function(enabled)
	if enabled then return end

	for _, ply in player.Iterator() do
		Chat:SetTyping(ply, false)
	end
end)

MODULE:OnUnload(function()
	Config:Unwatch("chat.typingIndicator", "chat/typing")
end)
