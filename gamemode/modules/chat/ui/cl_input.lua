local Chat = DarkRP.Chat
local Box = Chat.Box

if not Box then return end

local UI = DarkRP.UI
local Config = DarkRP.Config
local L = DarkRP.L
local INPUT_HEIGHT = 36
local FOCUS_SPEED = 14
local EDGE_INSET = 8
local ENGINE_TEXT_INSET = 3
local CHIP_HEIGHT = 18
local CHIP_PADDING = 7
local CHIP_GAP = 8
local CHIP_RADIUS = 3
local CHIP_TINT = 44
local COUNTER_SPACE = 64
local COUNTER_THRESHOLD = 0.75
local COUNTER_FORMAT = "%d / %d"
local HIGHLIGHT_ALPHA = 90
local COMMAND_NAME_PATTERN = "^[/!](%S+)"
local EMPTY = {}

local KEY_ACTIONS = {
	[KEY_ENTER] = "Submit",
	[KEY_PAD_ENTER] = "Submit",
	[KEY_TAB] = "Complete",
	[KEY_UP] = "Older",
	[KEY_DOWN] = "Newer",
}

local stroke = Color(0, 0, 0, 0)
local highlight = Color(0, 0, 0, 0)
local chipFill = Color(0, 0, 0, 0)

function Box:CommandChannels()
	if self.commandChannels then return self.commandChannels end

	local map = {}

	for _, channel in ipairs(Chat:GetChannels()) do
		for _, name in ipairs(channel.commands or EMPTY) do
			map[name] = channel
		end

		for _, name in ipairs(channel.inputCommands or EMPTY) do
			map[name] = channel
		end
	end

	self.commandChannels = map

	return map
end

function Box:ChannelFor(text, teamMode)
	for prefix, id in pairs(Chat.shortcuts) do
		if string.sub(text, 1, #prefix) == prefix then return Chat.channels[id], false end
	end

	local name = string.match(text, COMMAND_NAME_PATTERN)
	if name then return self:CommandChannels()[string.lower(name)], true end

	return Chat.channels[teamMode and "group" or "local"], false
end

local function paintEntry(inner, _, height)
	local colors = UI.colors

	if inner:GetText() == "" then
		UI:Text(inner.placeholder, "Chat", UI:Scale(ENGINE_TEXT_INSET), height / 2, colors.faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	inner:DrawTextEntryText(colors.text, UI:Tint(highlight, colors.accent, HIGHLIGHT_ALPHA), colors.text)
end

local INPUT = {}

function INPUT:Init()
	local entry = vgui.Create("DTextEntry", self)

	self.entry = entry
	self.focus = 0
	self.historyIndex = 0
	self.draft = ""
	self.counter = ""
	self.chipText = ""
	self.chipWidth = 0
	self.teamMode = false
	entry.placeholder = ""
	entry:Dock(FILL)
	entry:SetFont(UI:Font("Chat"))
	entry:SetPaintBackground(false)
	entry:SetDrawLanguageID(false)
	entry:SetTabbingDisabled(true)
	entry:SetHistoryEnabled(false)
	entry.Paint = paintEntry
	entry.OnChange = function() self:TextChanged() end
	entry.OnKeyCodeTyped = function(_, code) return self:HandleKey(code) end
	entry.AllowInput = function() return self:IsFull() end
	self:SetTall(UI:Scale(INPUT_HEIGHT))
	self:Describe("")
end

function INPUT:IsFull()
	return #self.entry:GetText() >= Config:Get("chat.maxLength")
end

function INPUT:ApplyMargins()
	local left = UI:Scale(EDGE_INSET) + self.chipWidth + UI:Scale(CHIP_GAP) - UI:Scale(ENGINE_TEXT_INSET)
	local right = self.counter ~= "" and UI:Scale(COUNTER_SPACE) or UI:Scale(EDGE_INSET)

	self.entry:DockMargin(left, 0, right, 0)
	self:InvalidateLayout()
end

function INPUT:Describe(text)
	local channel, isCommand = Box:ChannelFor(text, self.teamMode)
	local limit = Config:Get("chat.maxLength")
	local chipText = L("chat.box.command")
	local counter = ""

	self.chipColor = UI.colors.muted

	if channel then
		chipText = L(channel.name or channel.id)
		self.chipColor = channel.color
	elseif not isCommand then
		chipText = ""
	end

	if #text >= limit * COUNTER_THRESHOLD then
		counter = string.format(COUNTER_FORMAT, #text, limit)
	end

	self.overLimit = #text > limit

	if chipText == self.chipLabel and counter == self.counter then return end

	self.chipLabel = chipText
	self.chipText = string.upper(chipText)
	self.chipWidth = UI:TextSize(self.chipText, "Caption") + UI:Scale(CHIP_PADDING) * 2
	self.counter = counter
	self:ApplyMargins()
end

function INPUT:TextChanged()
	local text = self.entry:GetText()

	self:Describe(text)
	self.suggest:SetItems(Box:SuggestionsFor(text))
	hook.Run("ChatTextChanged", text)
end

function INPUT:SetText(text)
	self.entry:SetText(text)
	self.entry:SetCaretPos(utf8.len(text) or #text)
	self:TextChanged()
	self.entry:RequestFocus()
end

function INPUT:Insert(text)
	local current = self.entry:GetText()
	local spaced = current == "" or string.sub(current, -1) == " "

	self:SetText(current .. (spaced and "" or " ") .. text)
end

function INPUT:Accept(item)
	self:SetText(item.text)
end

function INPUT:Submit()
	local item = self.suggest.navigated and self.suggest:GetSelected()

	if item then
		self:Accept(item)

		return
	end

	Box:Submit(self.entry:GetText(), self.teamMode)
end

function INPUT:Complete()
	local item = self.suggest:GetSelected()

	if item then
		self:Accept(item)
	end

	self.entry:RequestFocus()
end

function INPUT:Recall(index)
	local sent = Box.sent
	if index < 0 or index > #sent then return end

	if self.historyIndex == 0 then
		self.draft = self.entry:GetText()
	end

	self.historyIndex = index
	self:SetText(index == 0 and self.draft or sent[#sent - index + 1])
	self.suggest:SetItems(EMPTY)
end

function INPUT:Older()
	if self.suggest:Move(-1) then return end

	self:Recall(self.historyIndex + 1)
end

function INPUT:Newer()
	if self.suggest:Move(1) then return end

	self:Recall(self.historyIndex - 1)
end

function INPUT:HandleKey(code)
	local action = KEY_ACTIONS[code]
	if not action then return false end

	self[action](self)

	return true
end

function INPUT:Begin(teamMode)
	self.teamMode = teamMode
	self.historyIndex = 0
	self.draft = ""
	self.entry.placeholder = L(teamMode and "chat.box.placeholder_team" or "chat.box.placeholder")
	self:SetText("")
end

function INPUT:Finish()
	self.entry:SetText("")
	self.entry:KillFocus()
	self:Describe("")
end

function INPUT:OnMousePressed()
	self.entry:RequestFocus()
end

function INPUT:Paint(width, height)
	local colors = UI.colors
	local inset = UI:Scale(EDGE_INSET)
	local middle = height / 2
	local chipHeight = UI:Scale(CHIP_HEIGHT)

	self.focus = UI:Approach(self.focus, self.entry:HasFocus() and 1 or 0, FOCUS_SPEED)
	UI:Card(0, 0, width, height, colors.sunken, UI:Blend(stroke, self.focus, colors.border, colors.accent))

	if self.chipText ~= "" then
		UI:Box(inset, middle - chipHeight / 2, self.chipWidth, chipHeight, UI:Tint(chipFill, self.chipColor, CHIP_TINT), UI:Scale(CHIP_RADIUS))
		UI:Text(self.chipText, "Caption", inset + self.chipWidth / 2, middle, self.chipColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if self.counter ~= "" then
		UI:Text(self.counter, "Caption", width - inset, middle, self.overLimit and colors.danger or colors.faint, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("DarkRP.ChatInput", INPUT, "EditablePanel")
