local MODULE = DarkRP.Modules:Get("notifications")
local Notify = DarkRP.Notify

local Lang = DarkRP.Lang
local Config = DarkRP.Config
local Events = DarkRP.Events
local TENTHS = 10
local MAX_HISTORY = 100
local SOUND_PREFERENCE = "notifications.sound"
local CONSOLE_PREFERENCE = "notifications.console"
local EMPTY = {}

local SOUNDS = {
	info = "buttons/lightswitch2.wav",
	success = "buttons/button14.wav",
	warning = "buttons/button15.wav",
	error = "buttons/button10.wav",
	money = "buttons/lightswitch2.wav",
}

local CONSOLE_COLORS = {
	info = Color(120, 200, 255),
	success = Color(80, 200, 120),
	warning = Color(240, 180, 70),
	error = Color(235, 90, 90),
	money = Color(110, 210, 130),
}

local CONSOLE_TEXT = Color(230, 230, 230)

Notify.active = Notify.active or {}
Notify.waiting = Notify.waiting or {}
Notify.history = Notify.history or {}

local function preference(key, default)
	local preferences = DarkRP.Services:Get("Preferences")
	if not preferences then return default end

	return preferences:Get(key)
end

local function resolveText(options)
	if not options.phrase then return options.text or "" end

	return Lang:Get(options.phrase, unpack(options.args or EMPTY))
end

function Notify:Find(key)
	for _, toast in ipairs(self.active) do
		if toast.key == key then return toast end
	end

	for _, toast in ipairs(self.waiting) do
		if toast.key == key then return toast end
	end
end

function Notify:Activate(toast)
	toast.shownAt = RealTime()
	toast.expiresAt = toast.shownAt + toast.duration
	self.active[#self.active + 1] = toast
end

function Notify:Merge(toast, text, amount, duration)
	toast.count = toast.count + 1
	toast.text = text
	toast.duration = duration
	toast.bumpedAt = RealTime()

	if amount then
		toast.amount = (toast.amount or 0) + amount
	end

	if toast.shownAt then
		toast.expiresAt = RealTime() + duration
	end
end

function Notify:Remember(toast)
	local history = self.history

	history[#history + 1] = {time = os.time(), type = toast.type, text = toast.text}

	if #history > MAX_HISTORY then
		table.remove(history, 1)
	end

	if preference(CONSOLE_PREFERENCE, true) then
		MsgC(CONSOLE_COLORS[toast.type], "[" .. toast.type .. "] ", CONSOLE_TEXT, toast.text, "\n")
	end
end

function Notify:Push(options)
	local kind = options.type or "info"
	local text = resolveText(options)
	local duration = options.duration and options.duration > 0 and options.duration or Config:Get("notifications.duration")
	local key = options.key and options.key ~= "" and options.key or (kind .. "|" .. text)
	local existing = self:Find(key)

	if existing then
		self:Merge(existing, text, options.amount, duration)

		return existing
	end

	local toast = {
		key = key,
		type = kind,
		title = options.title,
		text = text,
		amount = options.amount,
		duration = duration,
		count = 1,
	}

	if #self.active < Config:Get("notifications.maxVisible") then
		self:Activate(toast)
	else
		self.waiting[#self.waiting + 1] = toast
	end

	self:Remember(toast)

	if preference(SOUND_PREFERENCE, true) then
		surface.PlaySound(SOUNDS[kind])
	end

	Events:Emit("NotificationPushed", toast)

	return toast
end

function Notify:Advance()
	local now = RealTime()
	local active = self.active

	for i = #active, 1, -1 do
		if active[i].expiresAt <= now then
			table.remove(active, i)
		end
	end

	while #self.waiting > 0 and #active < Config:Get("notifications.maxVisible") do
		self:Activate(table.remove(self.waiting, 1))
	end
end

function Notify:Clear()
	self.active = {}
	self.waiting = {}
end

MODULE:Receive("notify/push", function(kind, isPhrase, text, arguments, duration, key, amount)
	Notify:Push({
		type = kind,
		phrase = isPhrase and text or nil,
		text = text,
		args = arguments,
		duration = duration / TENTHS,
		key = key,
		amount = amount,
	})
end)
