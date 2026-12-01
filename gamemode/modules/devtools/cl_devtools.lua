local MODULE = DarkRP.Modules:Get("devtools")
local Dev = DarkRP.Dev

local Net = DarkRP.Net
local Log = DarkRP.Log
local Profiler = DarkRP.Profiler
local L = DarkRP.L
local MAX_LINES = 600
local RETRY_DELAY = 1
local TIME_FORMAT = "%H:%M:%S"
local CLIENT_SUBSCRIPTION = "devtools/console"
local SERVER_COMMAND = "darkrp"
local PROFILER_COMMAND = "darkrp_devprofiler"
local COMMAND_PREFIX = "> "
local WARN_LEVEL = Log.LEVELS.warn
local OUTPUT_COLOR = Color(200, 220, 255)
local ORIGIN_TAGS = {server = "sv ", client = "cl "}

Dev.lines = Dev.lines or {}
Dev.revision = Dev.revision or 0
Dev.viewers = Dev.viewers or 0
Dev.streaming = Dev.streaming or false
Dev.wantStream = Dev.wantStream or false

local function compose(line)
	local category = line.category and ("[" .. line.category .. "] ") or ""

	return "[" .. os.date(TIME_FORMAT, line.time) .. "] " .. (ORIGIN_TAGS[line.origin] or "") .. category .. line.text
end

local function captureClient(entry)
	Dev:Append({
		text = entry.message,
		level = entry.level,
		category = entry.category,
		time = entry.time,
		origin = "client",
	})
end

function Dev:Append(line)
	local lines = self.lines

	line.time = line.time or os.time()
	line.display = line.origin == "output" and line.text or compose(line)
	lines[#lines + 1] = line

	if #lines > MAX_LINES then
		table.remove(lines, 1)
	end

	self.revision = self.revision + 1
end

function Dev:ClearLines()
	self.lines = {}
	self.revision = self.revision + 1
end

function Dev:CanUseConsole()
	return DarkRP.Permissions:Has(LocalPlayer(), "dev.console")
end

function Dev:SyncStream()
	if self.streaming == self.wantStream then return end

	if not Net:SendToServer("dev/log-subscribe", self.wantStream) then
		MODULE:Timer("retry-stream", RETRY_DELAY, 1, function() self:SyncStream() end)

		return
	end

	self.streaming = self.wantStream

	if self.streaming then
		Log:Subscribe(CLIENT_SUBSCRIPTION, captureClient)
	else
		Log:Unsubscribe(CLIENT_SUBSCRIPTION)
	end
end

function Dev:StopLocalStream()
	self.wantStream = false
	self.streaming = false
	Log:Unsubscribe(CLIENT_SUBSCRIPTION)
end

function Dev:SetStreaming(enabled)
	if not self:CanUseConsole() then
		self:StopLocalStream()

		return
	end

	self.wantStream = enabled
	self:SyncStream()
end

function Dev:AddViewer()
	self.viewers = self.viewers + 1
	self:SetStreaming(true)
end

function Dev:RemoveViewer()
	self.viewers = math.max(self.viewers - 1, 0)

	if self.viewers == 0 then
		self:SetStreaming(false)
	end
end

function Dev:RunCommand(text)
	local tokens = {}

	for token in string.gmatch(text, "%S+") do
		tokens[#tokens + 1] = token
	end

	if #tokens == 0 then return false end

	self:Append({text = COMMAND_PREFIX .. table.concat(tokens, " "), origin = "input"})
	RunConsoleCommand(SERVER_COMMAND, unpack(tokens))

	return true
end

MODULE:Receive("dev/print", function(lines)
	for _, text in ipairs(lines) do
		MsgC(OUTPUT_COLOR, text, "\n")
		Dev:Append({text = text, origin = "output"})
	end
end)

MODULE:Receive("dev/log", function(skipped, entries)
	for _, entry in ipairs(entries) do
		Dev:Append({
			text = entry.message,
			level = entry.level,
			category = entry.category,
			time = entry.time,
			origin = "server",
		})
	end

	if skipped > 0 then
		Dev:Append({text = L("dev.log_skipped", skipped), level = WARN_LEVEL, origin = "server"})
	end
end)

MODULE:On("NotificationPushed", "echo-notification", function(toast)
	if Dev.viewers == 0 then return end

	Dev:Append({text = toast.text, origin = "notice"})
end)

MODULE:On("PermissionsChanged", "follow-console-access", function()
	if Dev.viewers == 0 then return end

	Dev:SetStreaming(true)
end)

MODULE:OnUnload(function()
	Log:Unsubscribe(CLIENT_SUBSCRIPTION)
end)

concommand.Add(PROFILER_COMMAND, function(_, _, arguments)
	local action = arguments[1]

	if action == "start" then
		Profiler:Start()
	elseif action == "stop" then
		Profiler:Stop()
	else
		Profiler:Print({category = arguments[2]})
	end
end)

if Dev.streaming then
	Log:Subscribe(CLIENT_SUBSCRIPTION, captureClient)
end
