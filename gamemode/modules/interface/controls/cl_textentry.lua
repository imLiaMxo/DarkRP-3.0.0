local UI = DarkRP.UI

local FOCUS_SPEED = 14
local TEXT_INSET = 10
local ICON_RATIO = 0.42
local ICON_GAP = 8
local ENGINE_TEXT_INSET = 3
local ACTION_INSET = 4
local HIGHLIGHT_ALPHA = 90

local FORWARDED = {
	"SetText", "GetText", "SetValue", "GetValue", "SetNumeric", "GetNumeric", "SetUpdateOnType", "SetMultiline",
	"SetEditable", "SetEnterAllowed", "SetHistoryEnabled", "AddHistory", "SelectAllText", "SelectAllOnFocus",
	"SetCaretPos", "GetCaretPos", "RequestFocus", "KillFocus", "HasFocus", "IsEditing", "SetMaximumCharCount",
	"SetTabbingDisabled", "GetInt", "GetFloat",
}

local stroke = Color(0, 0, 0, 0)
local highlight = Color(0, 0, 0, 0)

local ENTRY = {}

local function paintInner(inner, _, height)
	local colors = UI.colors

	if inner:GetText() == "" and inner.placeholder ~= "" then
		UI:Text(inner.placeholder, "Body", UI:Scale(ENGINE_TEXT_INSET), height / 2, colors.faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	inner:DrawTextEntryText(colors.text, UI:Tint(highlight, colors.accent, HIGHLIGHT_ALPHA), colors.text)
end

function ENTRY:Init()
	local inner = vgui.Create("DTextEntry", self)

	self:SetTall(UI:Metric("buttonHeight"))
	self.entry = inner
	self.focus = 0
	inner.placeholder = ""
	inner:Dock(FILL)
	inner:SetFont(UI:Font("Body"))
	inner:SetDrawLanguageID(false)
	inner:SetPaintBackground(false)
	inner.Paint = paintInner
	inner.OnChange = function() self:Relay("OnChange") end
	inner.OnEnter = function(_, text) self:Relay("OnEnter", text) end
	inner.OnValueChange = function(_, text) self:Relay("OnValueChange", text) end
	self:ApplyInsets()
end

function ENTRY:Relay(name, ...)
	local callback = self[name]
	if not callback then return end

	callback(self, ...)
end

function ENTRY:ApplyInsets()
	local inset = UI:Scale(TEXT_INSET)
	local left = inset - UI:Scale(ENGINE_TEXT_INSET)

	if self.icon then
		left = inset + self:GetTall() * ICON_RATIO + UI:Scale(ICON_GAP) - UI:Scale(ENGINE_TEXT_INSET)
	end

	self.entry:DockMargin(left, 0, inset, 0)
end

function ENTRY:SetIcon(name)
	self.icon = name
	self:ApplyInsets()
end

function ENTRY:SetAction(icon, onClick)
	local inset = UI:Scale(ACTION_INSET)

	if IsValid(self.action) then
		self.action:Remove()
	end

	self.action = UI:IconButton(self, icon, function() onClick(self, self:GetText()) end, "primary")
	self.action:Dock(RIGHT)
	self.action:DockMargin(0, inset, inset, inset)
	self.action:SetWide(self:GetTall() - inset * 2)

	return self.action
end

function ENTRY:SetPlaceholderText(text)
	self.entry.placeholder = text or ""
end

function ENTRY:GetPlaceholderText()
	return self.entry.placeholder
end

function ENTRY:SetEnabled(enabled)
	self.entry:SetEnabled(enabled)
	self.entry:SetEditable(enabled)
end

function ENTRY:OnMousePressed()
	self.entry:RequestFocus()
end

function ENTRY:Paint(width, height)
	local colors = UI.colors

	self.focus = UI:Approach(self.focus, self.entry:HasFocus() and 1 or 0, FOCUS_SPEED)
	UI:Card(0, 0, width, height, colors.sunken, UI:Blend(stroke, self.focus, colors.border, colors.accent))

	if not self.icon then return end

	UI:Icon(self.icon, UI:Scale(TEXT_INSET), height / 2, height * ICON_RATIO, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

for _, method in ipairs(FORWARDED) do
	ENTRY[method] = function(self, ...)
		local inner = self.entry

		return inner[method](inner, ...)
	end
end

vgui.Register("DarkRP.TextEntry", ENTRY, "EditablePanel")

function UI:TextEntry(parent, placeholder, icon)
	local entry = vgui.Create("DarkRP.TextEntry", parent)

	entry:SetPlaceholderText(placeholder)
	entry:SetIcon(icon)

	return entry
end
