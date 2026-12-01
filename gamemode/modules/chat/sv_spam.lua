local MODULE = DarkRP.Modules:Get("chat")
local Chat = DarkRP.Chat

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Util = DarkRP.Util
local CurTime = CurTime
local NOISE_PATTERN = "[%s%p]+"

Chat.floodStates = Chat.floodStates or setmetatable({}, {__mode = "k"})

local function stateOf(ply)
	local state = Chat.floodStates[ply]
	if state then return state end

	state = {
		bucket = {tokens = Config:Get("chat.floodLimit"), last = CurTime()},
		mutedUntil = 0,
		recent = {},
	}
	Chat.floodStates[ply] = state

	return state
end

local function isRepeat(state, text, now)
	local window = Config:Get("chat.repeatWindow")
	local normalized = string.gsub(string.lower(text), NOISE_PATTERN, "")
	local recent = state.recent

	for seen, entry in pairs(recent) do
		if now - entry.at >= window then
			recent[seen] = nil
		end
	end

	local entry = recent[normalized]

	if not entry then
		recent[normalized] = {count = 1, at = now}

		return false
	end

	if entry.count >= Config:Get("chat.repeatLimit") then return true end

	entry.count = entry.count + 1
	entry.at = now

	return false
end

function Chat:IsFloodMuted(ply)
	local state = self.floodStates[ply]

	return state ~= nil and state.mutedUntil > CurTime()
end

function Chat:ClearFlood(ply)
	self.floodStates[ply] = nil
end

function Chat:CheckFlood(ply, text)
	if self:BypassesLimits(ply) then return nil end

	local state = stateOf(ply)
	local now = CurTime()

	if state.mutedUntil > now then
		return "chat.flood_muted", Util.FormatDuration(math.ceil(state.mutedUntil - now))
	end

	local limit, window = Config:Get("chat.floodLimit"), Config:Get("chat.floodWindow")

	if not Net.Consume(state.bucket, now, limit, limit / window) then
		local duration = Config:Get("chat.floodMute")

		state.mutedUntil = now + duration
		Events:Emit("PlayerChatFlooded", ply, duration)

		return "chat.flood_muted", Util.FormatDuration(duration)
	end

	if isRepeat(state, text, now) then return "chat.repeat" end

	return nil
end

MODULE:Hook("PlayerDisconnected", "forget-flood-state", function(ply)
	Chat:ClearFlood(ply)
end)
