local Events = DarkRP.Events or {}

DarkRP.Events = Events

local Profiler = DarkRP.Profiler
local EMPTY = {}

Events.listeners = Events.listeners or {}
Events.descriptions = Events.descriptions or {}
Events.counts = Events.counts or {}
Events.sequence = Events.sequence or 0
Events.tracing = Events.tracing or false

local function reportListenerError(err)
	ErrorNoHaltWithStack(err)
end

local function byPriority(left, right)
	if left.priority ~= right.priority then return left.priority > right.priority end

	return left.sequence < right.sequence
end

local function without(listeners, id)
	local kept = {}

	for i = 1, #listeners do
		if listeners[i].id ~= id then
			kept[#kept + 1] = listeners[i]
		end
	end

	return kept
end

function Events:On(event, id, callback, options)
	options = options or EMPTY
	self.sequence = self.sequence + 1

	local listeners = without(self.listeners[event] or EMPTY, id)

	listeners[#listeners + 1] = {
		id = id,
		callback = Profiler:Wrap("event", event .. " > " .. id, callback),
		priority = options.priority or 0,
		owner = options.owner,
		sequence = self.sequence,
	}

	table.sort(listeners, byPriority)
	self.listeners[event] = listeners
end

function Events:Once(event, id, callback, options)
	self:On(event, id, function(...)
		self:Off(event, id)

		return callback(...)
	end, options)
end

function Events:Off(event, id)
	local listeners = self.listeners[event]
	if not listeners then return end

	local kept = without(listeners, id)

	self.listeners[event] = #kept > 0 and kept or nil
end

function Events:OffOwner(owner)
	for event, listeners in pairs(self.listeners) do
		local kept = {}

		for i = 1, #listeners do
			if listeners[i].owner ~= owner then
				kept[#kept + 1] = listeners[i]
			end
		end

		self.listeners[event] = #kept > 0 and kept or nil
	end
end

function Events:Describe(event, description)
	self.descriptions[event] = description
end

function Events:Trace(event)
	self.counts[event] = (self.counts[event] or 0) + 1
	DarkRP.Log:Debug("events", "%s", event)
end

function Events:Emit(event, ...)
	if self.tracing then self:Trace(event) end

	local listeners = self.listeners[event]
	if not listeners then return end

	for i = 1, #listeners do
		xpcall(listeners[i].callback, reportListenerError, ...)
	end
end

function Events:Query(event, ...)
	if self.tracing then self:Trace(event) end

	local listeners = self.listeners[event]
	if not listeners then return end

	for i = 1, #listeners do
		local ok, first, second = xpcall(listeners[i].callback, reportListenerError, ...)
		if ok and first ~= nil then return first, second end
	end
end

function Events:Reduce(event, value, ...)
	if self.tracing then self:Trace(event) end

	local listeners = self.listeners[event]
	if not listeners then return value end

	for i = 1, #listeners do
		local ok, replacement = xpcall(listeners[i].callback, reportListenerError, value, ...)

		if ok and replacement ~= nil then
			value = replacement
		end
	end

	return value
end

function Events:Count(event)
	local listeners = self.listeners[event]

	return listeners and #listeners or 0
end
