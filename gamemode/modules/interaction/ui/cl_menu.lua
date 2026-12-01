local MODULE = DarkRP.Modules:Get("interaction")
local Interactions = DarkRP.Interactions

local UI = DarkRP.UI
local L = DarkRP.L
local IsValid = IsValid
local MENU_WIDTH = 320
local MENU_BASE_HEIGHT = 80
local MENU_ROW_HEIGHT = 44
local MAX_ROWS = 9
local KEY_ACTION = "interaction-menu"
local MENU_COMMAND = "darkrp_interact"

local NUMBER_KEYS = {
	[KEY_1] = 1,
	[KEY_2] = 2,
	[KEY_3] = 3,
	[KEY_4] = 4,
	[KEY_5] = 5,
	[KEY_6] = 6,
	[KEY_7] = 7,
	[KEY_8] = 8,
	[KEY_9] = 9,
}

local menu = {}

local function titleOf(target)
	if target:IsPlayer() then return target:Nick() end

	return L("interaction.menu_title")
end

local function choose(index)
	local definition, target = menu.available[index], menu.target
	if not definition then return end

	Interactions:CloseMenu()
	Interactions:Trigger(definition, target)
end

local function addEntry(parent, index, definition)
	local label = L("interaction.menu_entry", index, Interactions:LabelOf(definition))
	local button = UI:Button(parent, label, function() choose(index) end)

	button:Dock(TOP)
	button:DockMargin(0, 0, 0, UI:Metric("gap"))
end

local function watchTarget(frame)
	local watcher = vgui.Create("Panel", frame)

	watcher:SetSize(0, 0)
	watcher.Think = function()
		if IsValid(menu.target) then return end

		Interactions:CloseMenu()
	end
end

function Interactions:IsMenuOpen()
	return IsValid(menu.frame)
end

function Interactions:CloseMenu()
	if not IsValid(menu.frame) then return end

	menu.frame:Close()
	menu.frame = nil
end

function Interactions:ShowMenu(target, available)
	self:CloseMenu()

	local rows = math.min(#available, MAX_ROWS)
	local frame = UI:Frame(titleOf(target), MENU_WIDTH, MENU_BASE_HEIGHT + rows * MENU_ROW_HEIGHT)
	local scroll = UI:Scroll(frame)

	scroll:Dock(FILL)
	menu.frame = frame
	menu.target = target
	menu.available = available

	for index, definition in ipairs(available) do
		addEntry(scroll, index, definition)
	end

	frame.OnKeyCodePressed = function(_, code)
		if code == self:GetKey() then
			self:CloseMenu()

			return
		end

		local index = NUMBER_KEYS[code]

		if index then
			choose(index)
		end
	end

	watchTarget(frame)

	return frame
end

function Interactions:OpenMenu()
	if self:IsMenuOpen() then
		self:CloseMenu()

		return true
	end

	self:InvalidateFocus()
	self:UpdateFocus()

	local target, available = self:GetFocus()
	if not target or #available == 0 then return false end

	if #available == 1 and self:IsQuick() then
		self:Trigger(available[1], target)

		return true
	end

	self:ShowMenu(target, available)

	return true
end

UI:OnKey(KEY_ACTION, function()
	return Interactions:GetKey()
end, function()
	Interactions:OpenMenu()
end)

UI:OnBind("gm_showteam", KEY_ACTION, function()
	return Interactions:OpenMenu()
end)

concommand.Add(MENU_COMMAND, function()
	Interactions:OpenMenu()
end)

MODULE:OnUnload(function()
	UI:RemoveKey(KEY_ACTION)
	Interactions:CloseMenu()
end)
