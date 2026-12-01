local UI = DarkRP.UI

local L = DarkRP.L
local DIALOG_WIDTH = 420
local PROMPT_HEIGHT = 190
local CONFIRM_HEIGHT = 180
local CHOICE_ROW_HEIGHT = 44
local CHOICE_BASE_HEIGHT = 80
local CHOICE_MAX_ROWS = 8
local BUTTON_WIDTH = 120
local ALIGN_TOP_LEFT = 7

local function addActions(frame, confirmLabel, onConfirm, variant)
	local actions = UI:Panel(frame, false)

	actions:Dock(BOTTOM)
	actions:SetTall(UI:Metric("buttonHeight"))

	local confirm = UI:Button(actions, confirmLabel, onConfirm, variant or "primary")

	confirm:Dock(RIGHT)
	confirm:SetWide(UI:Scale(BUTTON_WIDTH))

	local cancel = UI:Button(actions, L("interface.cancel"), function() frame:Close() end)

	cancel:Dock(RIGHT)
	cancel:SetWide(UI:Scale(BUTTON_WIDTH))
	cancel:DockMargin(0, 0, UI:Metric("gap"), 0)

	return actions
end

function UI:Prompt(options)
	local frame = self:Frame(options.title, DIALOG_WIDTH, PROMPT_HEIGHT)
	local label = self:Label(frame, options.label or "", "Body", self.colors.muted)

	label:Dock(TOP)
	label:DockMargin(0, 0, 0, self:Metric("gap"))

	local entry = self:TextEntry(frame, options.placeholder)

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
	local label = self:Label(frame, options.text or "", "Body")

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
	local frame = self:Frame(options.title, DIALOG_WIDTH, CHOICE_BASE_HEIGHT + rows * CHOICE_ROW_HEIGHT)
	local scroll = self:Scroll(frame)

	scroll:Dock(FILL)

	for _, choice in ipairs(options.choices) do
		local button = self:Button(scroll, choice.label, function()
			frame:Close()
			options.onChoose(choice.value)
		end)

		button:Dock(TOP)
		button:DockMargin(0, 0, 0, self:Metric("gap"))
	end

	return frame
end
