local Compat = DarkRP.Compat or {}

DarkRP.Compat = Compat

local Log = DarkRP.Log
local CALLER_LEVEL = 3
local UNKNOWN_SITE = "unknown"

Compat.warnings = Compat.warnings or {}
Compat.order = Compat.order or {}
Compat.silent = Compat.silent or false

local function callSite(level)
	local info = debug.getinfo(level, "Sl")
	if not info then return UNKNOWN_SITE end

	return info.short_src .. ":" .. info.currentline
end

function Compat:Record(key, message, site)
	local id = key .. "@" .. site
	local entry = self.warnings[id]

	if entry then
		entry.count = entry.count + 1

		return entry
	end

	entry = {key = key, message = message, site = site, count = 1}
	self.warnings[id] = entry
	self.order[#self.order + 1] = entry

	if not self.silent then
		Log:Warn("compat", "%s (%s)", message, site)
	end

	return entry
end

function Compat:Warn(key, message, level)
	return self:Record(key, message, callSite(level or CALLER_LEVEL))
end

function Compat:Deprecated(name, replacement, level)
	local message = string.format("'%s' is deprecated", name)

	if replacement then
		message = message .. string.format(", use '%s' instead", replacement)
	end

	return self:Record(name, message, callSite(level or CALLER_LEVEL))
end

function Compat:Unsupported(name, detail, level)
	local message = string.format("'%s' is not supported", name)

	if detail then
		message = message .. ": " .. detail
	end

	return self:Record(name, message, callSite(level or CALLER_LEVEL))
end

function Compat:Wrap(name, replacement, callback)
	return function(...)
		self:Deprecated(name, replacement, CALLER_LEVEL + 1)

		return callback(...)
	end
end

function Compat:Report()
	return self.order
end

function Compat:Clear()
	self.warnings = {}
	self.order = {}
end
