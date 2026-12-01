local UI = DarkRP.UI

local L = DarkRP.L
local DIALOG_WIDTH = 440
local PROMPT_HEIGHT = 226
local CONFIRM_HEIGHT = 210
local CHOICE_BASE_HEIGHT = 86
local CHOICE_MAX_ROWS = 8
local ALIGN_TOP_LEFT = 7

local function addActions(frame, confirmLabel, onConfirm, variant)
	frame:AddAction(confirmLabel, onConfirm, variant or "primary", "check")
	frame:AddAction(L("interface.cancel"), function() frame:Close() end, "default", "close")
end

function UI:Prompt(options)
	local frame = self:Frame(options.title, DIALOG_WIDTH, PROMPT_HEIGHT)
	local label = self:Label(frame, options.label or "", "Body", self.colors.muted)

	label:Dock(TOP)
	label:DockMargin(0, 0, 0, self:Metric("gap"))

	local entry = self:TextEntry(frame, options.placeholder, options.icon or "edit")

	entry:Dock(TOP)
	entry:SetNumeric(options.numeric == true)
	entry:SetText(options.default or "")
	entry:RequestFocus()

	local function submit()
		local text = string.Trim(entry:GetText())
		if text == "" then return end

		frame:Close()
		options.onSubmit(text)
	end

	entry.OnEnter = submit
	addActions(frame, L("interface.submit"), submit)

	return frame
end

function UI:Confirm(options)
	local frame = self:Frame(options.title, DIALOG_WIDTH, CONFIRM_HEIGHT)
	local label = self:Label(frame, options.text or "", "Body", self.colors.muted)

	label:Dock(FILL)
	label:SetWrap(true)
	label:SetContentAlignment(ALIGN_TOP_LEFT)

	addActions(frame, options.confirmLabel or L("interface.confirm"), function()
		frame:Close()
		options.onConfirm()
	end, options.danger and "danger" or "primary")

	return frame
end

function UI:Choose(options)
	local rows = math.min(#options.choices, CHOICE_MAX_ROWS)
	local rowHeight = self.metrics.rowHeight + self.metrics.gap / 2
	local frame = self:Frame(options.title, DIALOG_WIDTH, CHOICE_BASE_HEIGHT + rows * rowHeight)
	local scroll = self:Scroll(frame)

	scroll:Dock(FILL)

	for _, choice in ipairs(options.choices) do
		local row = self:ListRow(scroll, choice.label, choice.icon, function()
			frame:Close()
			options.onChoose(choice.value)
		end)

		row:DockMargin(0, 0, 0, self:Metric("gap") / 2)
		row:SetChevron(true)
	end

	return frame
end
