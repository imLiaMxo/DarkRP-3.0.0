local UI = DarkRP.UI

local BINDER_WIDTH = 140

local BINDER = {}

function BINDER:Init()
	self:SetSize(UI:Scale(BINDER_WIDTH), UI:Metric("buttonHeight"))
end

function BINDER:Paint(width, height)
	local colors = UI.colors
	local waiting = self.Trapping == true

	UI:Box(0, 0, width, height, self:IsHovered() and colors.hover or colors.raised)

	if waiting then
		UI:Outline(0, 0, width, height, colors.accent)
	end

	UI:Text(self:GetText(), "BodyBold", width / 2, height / 2, waiting and colors.accentBright or colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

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
