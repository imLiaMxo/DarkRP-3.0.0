local Preferences = DarkRP.Preferences

local UI = DarkRP.UI
local L = DarkRP.L
local Lang = DarkRP.Lang
local TAB_ORDER = 900
local CONTROL_WIDTH = 300
local CATEGORY_PREFIX = "preferences.category."
local DEFAULT_DECIMALS = 2
local DEFAULT_ICON = "sliders"

local CATEGORY_ICONS = {
	general = "gear",
	interface = "palette",
	hud = "display",
	notifications = "bell",
	chat = "chat",
	voice = "mic",
	inventory = "bag",
	controls = "controller",
	voting = "check",
}

local function labelOf(definition)
	return definition.label and L(definition.label) or definition.key
end

local function categoryTitle(name)
	local phrase = CATEGORY_PREFIX .. name

	return Lang:Has(phrase) and L(phrase) or name
end

local BUILDERS = {}

function BUILDERS.boolean(parent, definition)
	return UI:Toggle(parent, Preferences:Get(definition.key) == true, function(checked)
		Preferences:Set(definition.key, checked)
	end), true
end

local function buildSlider(parent, definition, decimals)
	local slider = UI:Slider(parent, definition.min or 0, definition.max or 100, Preferences:Get(definition.key), decimals)

	slider.OnRelease = function(_, value)
		Preferences:Set(definition.key, value)
	end

	return slider
end

function BUILDERS.number(parent, definition)
	return buildSlider(parent, definition, DEFAULT_DECIMALS)
end

function BUILDERS.integer(parent, definition)
	return buildSlider(parent, definition, 0)
end

function BUILDERS.enum(parent, definition)
	local dropdown = UI:Dropdown(parent, "", function(option)
		Preferences:Set(definition.key, option)
	end)

	for _, option in ipairs(definition.options) do
		dropdown:AddChoice(option, option, option == Preferences:Get(definition.key))
	end

	return dropdown
end

function BUILDERS.key(parent, definition)
	return UI:Binder(parent, Preferences:Get(definition.key), function(code)
		Preferences:Set(definition.key, code)
	end)
end

function BUILDERS.string(parent, definition)
	local entry = UI:TextEntry(parent)

	entry:SetText(Preferences:Get(definition.key))
	entry.OnEnter = function(control)
		Preferences:Set(definition.key, control:GetText())
	end

	return entry
end

local function addPreference(parent, definition)
	local builder = BUILDERS[definition.control] or BUILDERS[definition.type]
	if not builder then return false end

	local control, fixed = builder(parent, definition)

	if not fixed then
		control:SetWide(UI:Scale(CONTROL_WIDTH))
	end

	UI:Field(parent, labelOf(definition), control)

	return true
end

local function addCategory(parent, category)
	local section = UI:Section(parent, categoryTitle(category.name), CATEGORY_ICONS[category.name] or DEFAULT_ICON)
	local rows = 0

	section:Dock(TOP)
	section:DockMargin(0, 0, 0, UI:Metric("padding"))

	for _, definition in ipairs(category.definitions) do
		if addPreference(section, definition) then
			rows = rows + 1
		end
	end

	section:FitRows(rows)
end

local function build(parent)
	local scroll = UI:Scroll(parent)

	scroll:Dock(FILL)

	for _, category in ipairs(Preferences:Categories()) do
		addCategory(scroll, category)
	end
end

UI.Menu:RegisterTab("preferences", {
	title = "preferences.tab",
	icon = "gear",
	order = TAB_ORDER,
	build = build,
})
