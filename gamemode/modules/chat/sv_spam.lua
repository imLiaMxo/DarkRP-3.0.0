local MODULE = DarkRP.Modules:Get("chat")
local Chat = DarkRP.Chat

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Util = DarkRP.Util
local CurTime = CurTime

Chat.floodStates = Chat.floodStates or setmetatable({}, {__mode = "k"})

local function stateOf(ply)
	local state = Chat.floodStates[ply]
	if state then return state end

	state = {
		bucket = {tokens = Config:Get("chat.floodLimit"), last = CurTime()},
		mutedUntil = 0,
		repeats = 0,
		lastAt = 0,
	}
	Chat.floodStates[ply] = state

	return state
end

local function isRepeat(state, text, now)
	local normalized = string.lower(text)
	local recent = now - state.lastAt < Config:Get("chat.repeatWindow")

	if normalized ~= state.lastText or not recent then
		state.lastText = normalized
		state.lastAt = now
		state.repeats = 1

		return false
	end

	if state.repeats >= Config:Get("chat.repeatLimit") then return true end

	state.repeats = state.repeats + 1
	state.lastAt = now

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
