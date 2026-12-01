local MODULE = DarkRP.Modules:Get("devtools")
local Dev = DarkRP.Dev

local Net = DarkRP.Net
local Log = DarkRP.Log
local Config = DarkRP.Config
local Permissions = DarkRP.Permissions
local SUBSCRIPTION_ID = "devtools/stream"
local STREAM_NODE = "dev.console"
local LOG_CHUNK = Dev.LOG_CHUNK
local NO_SKIPPED = 0

Dev.subscribers = Dev.subscribers or {}
Dev.logBuffer = Dev.logBuffer or {}
Dev.logSkipped = Dev.logSkipped or 0

local function capture(entry)
	local buffer = Dev.logBuffer

	buffer[#buffer + 1] = entry

	if #buffer <= Config:Get("dev.logBuffer") then return end

	table.remove(buffer, 1)
	Dev.logSkipped = Dev.logSkipped + 1
end

function Dev:IsSubscribed(ply)
	return self.subscribers[ply] == true
end

function Dev:SubscriberList()
	local list = {}

	for ply in pairs(self.subscribers) do
		list[#list + 1] = ply
	end

	return list
end

function Dev:SendBacklog(ply)
	local history = Log.history
	local first = math.max(#history - Config:Get("dev.logBacklog") + 1, 1)

	for start = first, #history, LOG_CHUNK do
		local chunk = {}

		for index = start, math.min(start + LOG_CHUNK - 1, #history) do
			chunk[#chunk + 1] = history[index]
		end

		Net:Send("dev/log", ply, NO_SKIPPED, chunk)
	end
end

function Dev:Unsubscribe(ply)
	self.subscribers[ply] = nil

	if next(self.subscribers) ~= nil then return end

	Log:Unsubscribe(SUBSCRIPTION_ID)
	self.logBuffer = {}
	self.logSkipped = 0
end

function Dev:PruneSubscribers()
	for _, ply in ipairs(self:SubscriberList()) do
		if not IsValid(ply) or not Permissions:Has(ply, STREAM_NODE) then
			self:Unsubscribe(ply)
		end
	end
end

function Dev:FlushLogs()
	self:PruneSubscribers()

	local buffer = self.logBuffer
	local recipients = self:SubscriberList()

	if #buffer == 0 or #recipients == 0 then return end

	local batch, remaining = {}, {}

	for index, entry in ipairs(buffer) do
		local target = index <= LOG_CHUNK and batch or remaining

		target[#target + 1] = entry
	end

	local skipped = math.min(self.logSkipped, self.MAX_SKIPPED)

	self.logBuffer = remaining
	self.logSkipped = 0
	Net:Send("dev/log", recipients, skipped, batch)
end

function Dev:Subscribe(ply)
	if not Permissions:Has(ply, STREAM_NODE) then return false end
	if self.subscribers[ply] then return true end

	self:FlushLogs()
	self.subscribers[ply] = true
	Log:Subscribe(SUBSCRIPTION_ID, capture)
	self:SendBacklog(ply)

	return true
end

MODULE:Receive("dev/log-subscribe", function(ply, enabled)
	if enabled then
		Dev:Subscribe(ply)
	else
		Dev:Unsubscribe(ply)
	end
end)

MODULE:Hook("PlayerDisconnected", "drop-log-subscriber", function(ply)
	Dev:Unsubscribe(ply)
end)

MODULE:OnUnload(function()
	Log:Unsubscribe(SUBSCRIPTION_ID)
end)

Config:Bind("dev.logStreamInterval", "devtools/stream-interval", function(interval)
	MODULE:Timer("flush-logs", interval, 0, function() Dev:FlushLogs() end)
end)

if next(Dev.subscribers) ~= nil then
	Log:Subscribe(SUBSCRIPTION_ID, capture)
end
