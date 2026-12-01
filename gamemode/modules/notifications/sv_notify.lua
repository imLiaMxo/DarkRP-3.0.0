local Notify = DarkRP.Notify

local Net = DarkRP.Net
local TENTHS = 10
local DEFAULT_TYPE = "info"
local EMPTY = {}
local KNOWN_TYPES = {}

for _, kind in ipairs(Notify.TYPES) do
	KNOWN_TYPES[kind] = true
end

local function stringify(arguments)
	local strings = {}

	for i = 1, math.min(#arguments, Notify.MAX_ARGUMENTS) do
		strings[i] = tostring(arguments[i])
	end

	return strings
end

local function pack(options)
	local kind = KNOWN_TYPES[options.type] and options.type or DEFAULT_TYPE
	local duration = math.Clamp(math.floor((options.duration or 0) * TENTHS), 0, Notify.MAX_DURATION)
	local text = options.phrase or options.text or ""

	return kind, options.phrase ~= nil, text, stringify(options.args or EMPTY), duration, options.key or "", options.amount
end

function Notify:Send(target, options)
	Net:Send("notify/push", target, pack(options))
end

function Notify:Broadcast(options)
	Net:Broadcast("notify/push", pack(options))
end

function Notify:Info(target, phrase, ...)
	self:Send(target, {type = "info", phrase = phrase, args = {...}})
end

function Notify:Success(target, phrase, ...)
	self:Send(target, {type = "success", phrase = phrase, args = {...}})
end

function Notify:Warning(target, phrase, ...)
	self:Send(target, {type = "warning", phrase = phrase, args = {...}})
end

function Notify:Error(target, phrase, ...)
	self:Send(target, {type = "error", phrase = phrase, args = {...}})
end

function Notify:Money(target, amount, phrase, ...)
	self:Send(target, {
		type = "money",
		phrase = phrase,
		args = {...},
		key = "money|" .. phrase,
		amount = amount,
	})
end
