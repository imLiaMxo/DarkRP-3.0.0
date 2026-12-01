local MODULE = DarkRP.Modules:Get("chat")
local Chat = DarkRP.Chat
local Box = Chat.Box

if not Box then return end

local GLOBAL_MODE = 1
local PLAYER_CHAT = "chat"
local NEWLINE_PATTERN = "[\r\n]+"

Box.engine = Box.engine or {
	AddText = chat.AddText,
	Open = chat.Open,
	Close = chat.Close,
	GetChatBoxPos = chat.GetChatBoxPos,
	GetChatBoxSize = chat.GetChatBoxSize,
}

local engine = Box.engine

function chat.AddText(...)
	if Box:IsActive() then
		Box:AddRaw({...})
	end

	return engine.AddText(...)
end

function chat.Open(mode)
	if Box:Open(mode ~= GLOBAL_MODE) then return end

	return engine.Open(mode)
end

function chat.Close()
	if Box:IsOpen() then
		Box:Close()

		return
	end

	return engine.Close()
end

function chat.GetChatBoxPos()
	if Box:IsActive() and IsValid(Box.panel) then return Box.panel:GetPos() end

	return engine.GetChatBoxPos()
end

function chat.GetChatBoxSize()
	if Box:IsActive() and IsValid(Box.panel) then return Box.panel:GetSize() end

	return engine.GetChatBoxSize()
end

MODULE:Hook("ChatText", "capture-engine-text", function(_, _, text, kind)
	if kind == PLAYER_CHAT or not Box:IsActive() then return end

	Box:AddSystem(string.Trim((string.gsub(text, NEWLINE_PATTERN, " "))), true)

	return true
end)

MODULE:OnUnload(function()
	for name, original in pairs(engine) do
		chat[name] = original
	end
end)
