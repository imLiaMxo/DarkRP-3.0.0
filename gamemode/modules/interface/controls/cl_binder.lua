local UI = DarkRP.UI

local BINDER_WIDTH = 140
local HOVER_SPEED = 14

local stroke = Color(0, 0, 0, 0)

local BINDER = {}

function BINDER:Init()
	self:SetSize(UI:Scale(BINDER_WIDTH), UI:Metric("buttonHeight"))
	self.hover = 0
end

function BINDER:Paint(width, height)
	local colors = UI.colors
	local waiting = self.Trapping == true

	self.hover = UI:Approach(self.hover, self:IsHovered() and 1 or 0, HOVER_SPEED)
	UI:Blend(stroke, self.hover, colors.border, colors.borderHover)
	UI:Card(0, 0, width, height, colors.sunken, waiting and colors.accent or stroke)
	UI:Text(self:GetText(), "Button", width / 2, height / 2, waiting and colors.accentBright or colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return true
end

vgui.Register("DarkRP.Binder", BINDER, "DBinder")

function UI:Binder(parent, value, onChange)
	local binder = vgui.Create("DarkRP.Binder", parent)

	binder:SetValue(value or 0)

	if onChange then
		binder.OnChange = function(_, code) onChange(code) end
	end

	return binder
end
