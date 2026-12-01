local Preferences = DarkRP.Preferences

local UI = DarkRP.UI
local L = DarkRP.L
local Lang = DarkRP.Lang
local TAB_ORDER = 900
local CONTROL_WIDTH = 260
local CATEGORY_PREFIX = "preferences.category."
local DEFAULT_DECIMALS = 2

local function labelOf(definition)
	return definition.label and L(definition.label) or definition.key
end

local function categoryTitle(name)
	local phrase = CATEGORY_PREFIX .. name

	return Lang:Has(phrase) and L(phrase) or name
end

local BUILDERS = {}

function BUILDERS.boolean(row, definition)
	local button = UI:Button(row, "", nil)

	local function refresh()
		local enabled = Preferences:Get(definition.key)

		button:SetLabel(L(enabled and "preferences.on" or "preferences.off"))
		button:SetVariant(enabled and "success" or "default")
	end

	button.DoClick = function()
		Preferences:Set(definition.key, not Preferences:Get(definition.key))
		refresh()
	end

	refresh()

	return button
end

local function buildSlider(row, definition, decimals)
	local slider = vgui.Create("DNumSlider", row)

	slider:SetText("")
	slider:SetMin(definition.min or 0)
	slider:SetMax(definition.max or 100)
	slider:SetDecimals(decimals)
	slider:SetValue(Preferences:Get(definition.key))
	slider.OnValueChanged = function(_, value)
		Preferences:Set(definition.key, math.Round(value, decimals))
	end

	return slider
end

function BUILDERS.number(row, definition)
	return buildSlider(row, definition, DEFAULT_DECIMALS)
end

function BUILDERS.integer(row, definition)
	return buildSlider(row, definition, 0)
end

function BUILDERS.enum(row, definition)
	local combo = vgui.Create("DComboBox", row)

	for _, option in ipairs(definition.options) do
		combo:AddChoice(option, option, option == Preferences:Get(definition.key))
	end

	combo.OnSelect = function(_, _, _, option)
		Preferences:Set(definition.key, option)
	end

	return combo
end

function BUILDERS.key(row, definition)
	local binder = vgui.Create("DBinder", row)

	binder:SetValue(Preferences:Get(definition.key))
	binder.OnChange = function(_, code)
		Preferences:Set(definition.key, code)
	end

	return binder
end

function BUILDERS.string(row, definition)
	local entry = UI:TextEntry(row)

	entry:SetText(Preferences:Get(definition.key))
	entry.OnEnter = function(control)
		Preferences:Set(definition.key, control:GetText())
	end

	return entry
end

local function addPreference(parent, definition)
	local builder = BUILDERS[definition.control] or BUILDERS[definition.type]
	if not builder then return end

	local row = UI:Row(parent)
	local label = UI:Label(row, labelOf(definition), "Body")

	label:Dock(FILL)

	local control = builder(row, definition)

	control:Dock(RIGHT)
	control:SetWide(UI:Scale(CONTROL_WIDTH))
end

local function build(parent)
	local scroll = UI:Scroll(parent)

	scroll:Dock(FILL)

	for _, category in ipairs(Preferences:Categories()) do
		local heading = UI:Label(scroll, categoryTitle(category.name), "Heading", UI.colors.accent)

		heading:Dock(TOP)
		heading:DockMargin(0, UI:Metric("gap"), 0, UI:Metric("gap"))

		for _, definition in ipairs(category.definitions) do
			addPreference(scroll, definition)
		end
	end
end

UI.Menu:RegisterTab("preferences", {
	title = "preferences.tab",
	order = TAB_ORDER,
	build = build,
})
