local MODULE = DarkRP.Modules:Get("devtools")
local Dev = DarkRP.Dev

local UI = DarkRP.UI
local Log = DarkRP.Log
local L = DarkRP.L
local CONSOLE_WIDTH = 1000
local CONSOLE_HEIGHT = 640
local LINE_HEIGHT = 18
local WHEEL_LINES = 3
local FILTER_WIDTH = 180
local CLEAR_WIDTH = 110
local TAB_ORDER = 950
local MONO_FONT = "Mono"
local MONO_FAMILY = "Courier New"
local MONO_SIZE = 15
local MONO_WEIGHT = 500
local LOWEST_LEVEL = 1
local CONSOLE_COMMAND = "darkrp_devconsole"
local LEVEL_COLORS = {"muted", "text", "warning", "danger"}
local ORIGIN_COLORS = {output = "text", input = "accent", notice = "success"}
local DEFAULT_COLOR = "text"

local function buildMonoFont()
	surface.CreateFont(UI:Font(MONO_FONT), {
		font = MONO_FAMILY,
		size = UI:Scale(MONO_SIZE),
		weight = MONO_WEIGHT,
		antialias = true,
	})
end

local function colorOf(line)
	local name = ORIGIN_COLORS[line.origin] or LEVEL_COLORS[line.level] or DEFAULT_COLOR

	return UI.colors[name]
end

local VIEW = {}

function VIEW:Init()
	self.offset = 0
	self.revision = -1
	self.filtered = {}
	self.minLevel = LOWEST_LEVEL
	self.category = ""
	self.search = ""
	Dev:AddViewer()
end

function VIEW:OnRemove()
	Dev:RemoveViewer()
end

function VIEW:SetFilter(minLevel, category, search)
	self.minLevel = minLevel or self.minLevel
	self.category = string.lower(category or self.category)
	self.search = string.lower(search or self.search)
	self.revision = -1
end

function VIEW:Matches(line)
	if line.level and line.level < self.minLevel then return false end

	if self.category ~= "" then
		local category = string.lower(line.category or "")

		if not string.find(category, self.category, 1, true) then return false end
	end

	if self.search == "" then return true end

	return string.find(string.lower(line.text), self.search, 1, true) ~= nil
end

function VIEW:Refilter()
	local filtered = {}

	for _, line in ipairs(Dev.lines) do
		if self:Matches(line) then
			filtered[#filtered + 1] = line
		end
	end

	self.filtered = filtered
	self.revision = Dev.revision
	self.offset = math.Clamp(self.offset, 0, math.max(#filtered - 1, 0))
end

function VIEW:OnMouseWheeled(delta)
	self.offset = math.Clamp(self.offset + delta * WHEEL_LINES, 0, math.max(#self.filtered - 1, 0))
end

function VIEW:Paint(width, height)
	if self.revision ~= Dev.revision then
		self:Refilter()
	end

	local padding = UI:Metric("gap")
	local lineHeight = UI:Scale(LINE_HEIGHT)
	local visible = math.floor((height - padding * 2) / lineHeight)
	local last = #self.filtered - self.offset
	local y = height - padding - lineHeight

	UI:Card(0, 0, width, height, UI.colors.sunken, UI.colors.border)

	for index = last, math.max(last - visible + 1, 1), -1 do
		local line = self.filtered[index]

		UI:Text(line.display, MONO_FONT, padding, y, colorOf(line))
		y = y - lineHeight
	end
end

vgui.Register("DarkRP.DevLog", VIEW, "DPanel")

local function buildFilters(parent, target)
	local gap = UI:Metric("gap")
	local filters = UI:Row(parent)
	local level = UI:Dropdown(filters)

	level:Dock(LEFT)
	level:SetWide(UI:Scale(FILTER_WIDTH))
	level:DockMargin(0, 0, gap, 0)

	for index, label in ipairs(Log.LEVEL_LABELS) do
		level:AddChoice(label, index, index == LOWEST_LEVEL)
	end

	level.OnSelect = function(_, _, _, minLevel)
		target.view:SetFilter(minLevel)
	end

	local category = UI:TextEntry(filters, L("dev.filter_category"))

	category:Dock(LEFT)
	category:SetWide(UI:Scale(FILTER_WIDTH))
	category:DockMargin(0, 0, gap, 0)
	category:SetUpdateOnType(true)
	category.OnValueChange = function(_, text)
		target.view:SetFilter(nil, text)
	end

	local clear = UI:Button(filters, L("dev.clear"), function() Dev:ClearLines() end)

	clear:Dock(RIGHT)
	clear:SetWide(UI:Scale(CLEAR_WIDTH))
	clear:DockMargin(gap, 0, 0, 0)

	local search = UI:TextEntry(filters, L("dev.filter_search"))

	search:Dock(FILL)
	search:SetUpdateOnType(true)
	search.OnValueChange = function(_, text)
		target.view:SetFilter(nil, nil, text)
	end
end

function Dev:BuildConsole(parent)
	local target = {}

	buildFilters(parent, target)

	local entry = UI:TextEntry(parent, L("dev.command_placeholder"))

	entry:Dock(BOTTOM)
	entry:DockMargin(0, UI:Metric("gap"), 0, 0)
	entry.OnEnter = function(control)
		if Dev:RunCommand(control:GetText()) then
			control:SetText("")
		end

		control:RequestFocus()
	end

	target.view = vgui.Create("DarkRP.DevLog", parent)
	target.view:Dock(FILL)

	return target.view, entry
end

function Dev:OpenConsole()
	if not self:CanUseConsole() then
		chat.AddText(UI.colors.danger, L("dev.no_access"))

		return
	end

	if IsValid(self.consoleFrame) then
		self.consoleFrame:Close()
	end

	self.consoleFrame = UI:Frame(L("dev.console_title"), CONSOLE_WIDTH, CONSOLE_HEIGHT, "terminal")
	self:BuildConsole(self.consoleFrame)

	return self.consoleFrame
end

MODULE:On("InterfaceRescaled", "rebuild-mono-font", buildMonoFont)

UI.Menu:RegisterTab("devconsole", {
	title = "dev.tab",
	icon = "code",
	order = TAB_ORDER,
	canSee = function() return Dev:CanUseConsole() end,
	build = function(parent) Dev:BuildConsole(parent) end,
})

concommand.Add(CONSOLE_COMMAND, function()
	Dev:OpenConsole()
end)

buildMonoFont()
