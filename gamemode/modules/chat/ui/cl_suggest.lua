local Chat = DarkRP.Chat
local Box = Chat.Box

if not Box then return end

local UI = DarkRP.UI
local Config = DarkRP.Config
local CommandList = DarkRP.CommandList
local Permissions = DarkRP.Permissions
local Lang = DarkRP.Lang
local L = DarkRP.L
local team = team
local ROW_HEIGHT = 30
local MAX_ROWS = 6
local PADDING = 4
local TEXT_INSET = 12
local DOT_SIZE = 8
local DOT_GAP = 10
local DETAIL_GAP = 12
local ACCENT_WIDTH = 2
local COMMAND_PATTERN = "^[/!](%S*)$"
local USAGE_PATTERN = "^[/!](%S+)%s"
local MENTION_PATTERN = "@([^%s@]*)$"
local EVERYONE = "everyone"
local EMPTY = {}

local SUGGEST = {}

function SUGGEST:Init()
	self.items = EMPTY
	self.selected = 1
	self.navigated = false
	self:SetVisible(false)
end

function SUGGEST:SetItems(items)
	self.items = items
	self.selected = 1
	self.navigated = false
	self:SetVisible(#items > 0)
	self:SetTall(#items * UI:Scale(ROW_HEIGHT) + UI:Scale(PADDING) * 2)

	if IsValid(self:GetParent()) then
		self:GetParent():InvalidateLayout()
	end
end

function SUGGEST:HasChoices()
	local first = self.items[1]

	return first ~= nil and not first.hint
end

function SUGGEST:Move(delta)
	if not self:HasChoices() then return false end

	self.selected = (self.selected - 1 + delta) % #self.items + 1
	self.navigated = true

	return true
end

function SUGGEST:GetSelected()
	if not self:HasChoices() then return nil end

	return self.items[self.selected]
end

function SUGGEST:PaintRow(item, index, y, width, height)
	local colors = UI.colors
	local selected = index == self.selected and not item.hint
	local x = UI:Scale(TEXT_INSET)
	local middle = y + height / 2

	if selected then
		UI:Box(UI:Scale(PADDING), y, width - UI:Scale(PADDING) * 2, height, colors.hover, UI:Metric("radius"))
		UI:Rect(UI:Scale(PADDING), y + height / 4, UI:Scale(ACCENT_WIDTH), height / 2, colors.accent)
	end

	if item.color then
		UI:Circle(x + UI:Scale(DOT_SIZE) / 2, middle, UI:Scale(DOT_SIZE), item.color)
		x = x + UI:Scale(DOT_SIZE) + UI:Scale(DOT_GAP)
	end

	local labelWidth = UI:Text(item.label, "BodyBold", x, middle, selected and colors.text or colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	UI:Text(item.detail, "Small", x + labelWidth + UI:Scale(DETAIL_GAP), middle, colors.faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function SUGGEST:Paint(width, height)
	local colors = UI.colors
	local rowHeight = UI:Scale(ROW_HEIGHT)

	UI:Card(0, 0, width, height, colors.surface, colors.border, UI:Metric("radius"))

	for index, item in ipairs(self.items) do
		self:PaintRow(item, index, UI:Scale(PADDING) + (index - 1) * rowHeight, width, rowHeight)
	end
end

function SUGGEST:RowAt(localY)
	return math.floor((localY - UI:Scale(PADDING)) / UI:Scale(ROW_HEIGHT)) + 1
end

function SUGGEST:OnCursorMoved(_, localY)
	local index = self:RowAt(localY)

	if self.items[index] and self:HasChoices() then
		self.selected = index
	end
end

function SUGGEST:OnMousePressed()
	local _, localY = self:LocalCursorPos()
	local item = self.items[self:RowAt(localY)]

	if item and not item.hint and self.OnAccept then
		self:OnAccept(item)
	end
end

vgui.Register("DarkRP.ChatSuggest", SUGGEST, "Panel")

local function describe(command)
	local description = command.description

	return Lang:Has(description) and L(description) or description
end

function Box:CommandSuggestions(partial)
	local items = {}

	for _, command in ipairs(CommandList:Get()) do
		if #items >= MAX_ROWS then break end

		if string.sub(command.name, 1, #partial) == partial then
			items[#items + 1] = {label = "/" .. command.name, detail = describe(command), text = "/" .. command.name .. " "}
		end
	end

	return items
end

function Box:UsageHint(name)
	for _, command in ipairs(CommandList:Get()) do
		if command.name == name then return {{label = command.usage, detail = describe(command), hint = true}} end
	end

	return EMPTY
end

local function mentionItem(stem, name, detail, color)
	return {label = name, detail = detail, color = color, text = stem .. "@" .. name .. " "}
end

function Box:MentionSuggestions(text, partial)
	local items = {}
	local stem = string.sub(text, 1, #text - #partial - 1)
	local lowered = string.lower(partial)

	for _, ply in player.Iterator() do
		if #items >= MAX_ROWS then break end

		if ply ~= LocalPlayer() and string.find(string.lower(ply:Nick()), lowered, 1, true) then
			items[#items + 1] = mentionItem(stem, ply:Nick(), team.GetName(ply:Team()), team.GetColor(ply:Team()))
		end
	end

	local everyone = #items < MAX_ROWS and string.find(EVERYONE, lowered, 1, true) == 1

	if everyone and Permissions:Has(LocalPlayer(), "chat.mention_everyone") then
		items[#items + 1] = mentionItem(stem, EVERYONE, L("chat.box.everyone"), UI.colors.warning)
	end

	return items
end

function Box:SuggestionsFor(text)
	local command = string.match(text, COMMAND_PATTERN)
	if command then return self:CommandSuggestions(string.lower(command)) end

	local partial = string.match(text, MENTION_PATTERN)
	if partial and Config:Get("chat.mentions") then return self:MentionSuggestions(text, partial) end

	local name = string.match(text, USAGE_PATTERN)
	if name then return self:UsageHint(string.lower(name)) end

	return EMPTY
end
