local UI = DarkRP.UI

local TEXT_INSET = 10
local ICON_INSET = 12
local ICON_SCALE = 0.85
local ENGINE_TEXT_INSET = 3

local FORWARDED = {
	"SetText", "GetText", "SetValue", "GetValue", "SetNumeric", "GetNumeric", "SetUpdateOnType", "SetMultiline",
	"SetEditable", "SetEnterAllowed", "SetHistoryEnabled", "AddHistory", "SelectAllText", "SelectAllOnFocus",
	"SetCaretPos", "GetCaretPos", "RequestFocus", "KillFocus", "HasFocus", "IsEditing", "SetMaximumCharCount",
	"SetTabbingDisabled", "GetInt", "GetFloat",
}

local ENTRY = {}

local function paintInner(inner, width, height)
	local colors = UI.colors

	if inner:GetText() == "" and inner.placeholder ~= "" then
		UI:Text(inner.placeholder, "Body", UI:Scale(ENGINE_TEXT_INSET), height / 2, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	inner:DrawTextEntryText(colors.text, colors.accent, colors.text)
end

local function paintAction(button, width, height)
	local radius = UI:Metric("radius")

	UI:BoxEx(0, 0, width, height, UI.colors.accent, 0, radius, 0, radius)
	button:PaintHover(width, height, true)
	button:PaintContent(width, height, UI.colors.text)

	return true
end

function ENTRY:Init()
	local inner = vgui.Create("DTextEntry", self)

	self:SetTall(UI:Metric("buttonHeight"))
	self.entry = inner
	inner.placeholder = ""
	inner:Dock(FILL)
	inner:SetFont(UI:Font("Body"))
	inner:SetDrawLanguageID(false)
	inner:SetPaintBackground(false)
	inner.Paint = paintInner
	inner.OnChange = function() self:Relay("OnChange") end
	inner.OnEnter = function(_, text) self:Relay("OnEnter", text) end
	inner.OnValueChange = function(_, text) self:Relay("OnValueChange", text) end
	inner.OnGetFocus = function() self:Relay("OnGetFocus") end
	inner.OnLoseFocus = function() self:Relay("OnLoseFocus") end
	self:ApplyInsets()
end

function ENTRY:Relay(name, ...)
	local callback = self[name]
	if not callback then return end

	callback(self, ...)
end

function ENTRY:ApplyInsets()
	local left = UI:Scale(TEXT_INSET - ENGINE_TEXT_INSET)

	if self.icon then
		left = UI:Scale(ICON_INSET) * 2 + UI:Metric("iconSize") * ICON_SCALE - UI:Scale(ENGINE_TEXT_INSET)
	end

	self.entry:DockMargin(left, 0, UI:Scale(TEXT_INSET), 0)
end

function ENTRY:SetIcon(name)
	self.icon = name
	self:ApplyInsets()
end

function ENTRY:SetAction(icon, onClick)
	if IsValid(self.action) then
		self.action:Remove()
	end

	self.action = UI:IconButton(self, icon, function() onClick(self, self:GetText()) end, "primary")
	self.action:Dock(RIGHT)
	self.action:SetWide(self:GetTall())
	self.action.radius = 0
	self.action.Paint = paintAction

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

function ENTRY:PerformLayout(_, height)
	if not IsValid(self.action) then return end

	self.action:SetWide(height)
end

function ENTRY:Paint(width, height)
	local colors = UI.colors

	UI:Box(0, 0, width, height, colors.raised)

	if self.icon then
		local size = UI:Metric("iconSize") * ICON_SCALE

		UI:Icon(self.icon, UI:Scale(ICON_INSET), height / 2, size, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

function ENTRY:PaintOver(width, height)
	if not self.entry:HasFocus() then return end

	UI:Outline(0, 0, width, height, UI.colors.accent)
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
