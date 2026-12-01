local MODULE = DarkRP.Modules:Get("chat")
local Chat = DarkRP.Chat
local UI = DarkRP.Services:Get("UI")

if not UI then return end

local Box = Chat.Box or {}

Chat.Box = Box

local Events = DarkRP.Events
local Permissions = DarkRP.Permissions
local MAX_ENTRIES = 300
local MAX_SENT = 50
local DEFAULT_ORDER = 100
local ALL_TAB = "all"
local DEFAULT_TAB = "local"
local BOX_PREFERENCE = "chat.customBox"
local SOUND_PREFERENCE = "chat.mentionSound"
local MENTION_SOUND = "buttons/blip1.wav"
local ECHO_COLOR = Color(230, 230, 230)

Box.entries = Box.entries or {}
Box.sent = Box.sent or {}
Box.tabs = Box.tabs or {}
Box.unread = Box.unread or {}
Box.layoutVersion = Box.layoutVersion or 0
Box.selectedTab = Box.selectedTab or ALL_TAB
Box.ALL_TAB = ALL_TAB

local function byOrder(left, right)
	if left.order ~= right.order then return left.order < right.order end

	return left.id < right.id
end

function Box:Preference(key, default)
	local preferences = DarkRP.Services:Get("Preferences")
	if not preferences then return default end

	local value = preferences:Get(key)
	if value == nil then return default end

	return value
end

function Box:IsActive()
	return self:Preference(BOX_PREFERENCE, true) ~= false
end

function Box:RegisterTab(id, definition)
	definition.id = id
	definition.order = definition.order or DEFAULT_ORDER
	self.tabs[id] = definition
	Events:Emit("ChatTabsChanged")

	return definition
end

function Box:RemoveTab(id)
	self.tabs[id] = nil
	Events:Emit("ChatTabsChanged")
end

function Box:GetTabs()
	local visible = {}

	for _, definition in pairs(self.tabs) do
		if not definition.canSee or definition.canSee(LocalPlayer()) then
			visible[#visible + 1] = definition
		end
	end

	table.sort(visible, byOrder)

	return visible
end

function Box:Shows(entry, tab)
	return tab == ALL_TAB or entry.tab == tab
end

function Box:SelectTab(id)
	if not self.tabs[id] then return end

	self.selectedTab = id
	self.unread[id] = nil
	Events:Emit("ChatTabSelected", id)
end

function Box:Invalidate()
	self.layoutVersion = self.layoutVersion + 1
	Events:Emit("ChatLayoutInvalidated")
end

function Box:Alert(entry)
	if not entry.mentioned or entry.own then return end

	if self:Preference(SOUND_PREFERENCE, true) ~= false then
		surface.PlaySound(MENTION_SOUND)
	end

	Events:Emit("PlayerMentioned", entry)
end

function Box:Add(entry)
	local entries = self.entries
	local tab = entry.tab or ALL_TAB

	entry.tab = tab
	entry.time = entry.time or os.time()
	entry.shownAt = RealTime()
	entries[#entries + 1] = entry

	if #entries > MAX_ENTRIES then
		table.remove(entries, 1)
	end

	self:Compose(entry)

	if tab ~= ALL_TAB and self.selectedTab ~= ALL_TAB and tab ~= self.selectedTab then
		self.unread[tab] = true
	end

	self:Alert(entry)
	Events:Emit("ChatEntryAdded", entry)

	return entry
end

function Box:AddChat(message)
	local channel = Chat.channels[message.channel]

	message.kind = "chat"
	message.tab = channel.tab or DEFAULT_TAB
	message.own = message.speakerIndex == Chat:LocalIndex()
	self:Add(message)
	MsgC(ECHO_COLOR, message.plain, "\n")

	return message
end

function Box:AddSystem(text, untrusted)
	local entry = self:Add({kind = "system", text = text, untrusted = untrusted == true})

	MsgC(ECHO_COLOR, entry.plain, "\n")

	return entry
end

function Box:AddRaw(parts)
	return self:Add({kind = "raw", parts = parts})
end

function Box:Clear()
	self.entries = {}
	self.unread = {}
	Events:Emit("ChatLayoutInvalidated")
end

function Box:RememberSent(text)
	local sent = self.sent

	if sent[#sent] == text then return end

	sent[#sent + 1] = text

	if #sent > MAX_SENT then
		table.remove(sent, 1)
	end
end

Box:RegisterTab(ALL_TAB, {label = "chat.tab.all", order = 10})
Box:RegisterTab(DEFAULT_TAB, {label = "chat.tab.local", order = 20})
Box:RegisterTab("ooc", {label = "chat.tab.ooc", order = 30})
Box:RegisterTab("group", {label = "chat.tab.group", order = 40})
Box:RegisterTab("pm", {label = "chat.tab.pm", order = 50})

Box:RegisterTab("staff", {
	label = "chat.tab.staff",
	order = 60,
	canSee = function(ply) return Permissions:Has(ply, "chat.staff") end,
})

local preferences = DarkRP.Services:Get("Preferences")

if preferences then
	preferences:Watch("chat.timestamps", "chat/box", function() Box:Invalidate() end)

	MODULE:OnUnload(function()
		preferences:Unwatch("chat.timestamps", "chat/box")
	end)
end

MODULE:On("InterfaceRescaled", "invalidate-chat-layout", function()
	Box:Invalidate()
end)
