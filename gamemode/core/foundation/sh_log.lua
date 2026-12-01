local Log = DarkRP.Log or {}

DarkRP.Log = Log

local LEVELS = {debug = 1, info = 2, warn = 3, error = 4}
local LEVEL_LABELS = {"debug", "info", "warn", "error"}
local LEVEL_COLORS = {
	Color(150, 150, 150),
	Color(120, 200, 255),
	Color(255, 200, 80),
	Color(255, 95, 95),
}
local BRAND_COLOR = Color(70, 160, 255)
local TEXT_COLOR = Color(235, 235, 235)
local MAX_HISTORY = 512

Log.LEVELS = LEVELS
Log.LEVEL_LABELS = LEVEL_LABELS
Log.history = Log.history or {}
Log.subscribers = Log.subscribers or {}
Log.categoryLevels = Log.categoryLevels or {}
Log.level = Log.level or LEVELS.info

local function reportSubscriberError(err)
	ErrorNoHaltWithStack(err)
end

function Log:SetLevel(level, category)
	local value = LEVELS[level]
	if not value then return false end

	if category then
		self.categoryLevels[category] = value
	else
		self.level = value
	end

	return true
end

function Log:ClearLevel(category)
	self.categoryLevels[category] = nil
end

function Log:IsEnabled(level, category)
	return level >= (self.categoryLevels[category] or self.level)
end

function Log:Subscribe(id, callback)
	self.subscribers[id] = callback
end

function Log:Unsubscribe(id)
	self.subscribers[id] = nil
end

function Log:Write(level, category, message, ...)
	if not self:IsEnabled(level, category) then return end

	if select("#", ...) > 0 then
		message = string.format(message, ...)
	end

	local entry = {time = os.time(), level = level, category = category, message = message}
	local history = self.history
	local tag = "[" .. LEVEL_LABELS[level] .. "] [" .. category .. "] "

	history[#history + 1] = entry

	if #history > MAX_HISTORY then
		table.remove(history, 1)
	end

	MsgC(BRAND_COLOR, "[DarkRP] ", LEVEL_COLORS[level], tag, TEXT_COLOR, message, "\n")

	for _, callback in pairs(self.subscribers) do
		xpcall(callback, reportSubscriberError, entry)
	end
end

function Log:Debug(category, message, ...)
	self:Write(LEVELS.debug, category, message, ...)
end

function Log:Info(category, message, ...)
	self:Write(LEVELS.info, category, message, ...)
end

function Log:Warn(category, message, ...)
	self:Write(LEVELS.warn, category, message, ...)
end

function Log:Error(category, message, ...)
	self:Write(LEVELS.error, category, message, ...)
end
