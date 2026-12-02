local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local UI = DarkRP.Services:Get("UI")
if not UI then return end

local L = DarkRP.L
local Window = Inventory.Window or {}
local Context = Inventory.Context or {}

Inventory.Window = Window
Inventory.Context = Context

local MENU_COMMAND = "darkrp_inventory"
local STORE_COMMAND = "darkrp_inventory_store"
local KEY_PREFERENCE = "inventory.key"
local TEXT_ENTRY_CLASS = "TextEntry"
local CONTEXT_BINDING = "+menu_context"
local TAB_ID = "inventory"
local TAB_ORDER = 25
local WINDOW_SLOT = 58
local CONTEXT_SLOT = 52
local CONTEXT_MARGIN = 12
local SECTION_GAP = 16
local MAX_SCREEN = 0.96
local MAX_CONTEXT_HEIGHT = 0.55
local RISE = 24
local RISE_TIME = 0.3
local RISE_EASE = 0.3
local HALF = 0.5

local function menuKey()
	local preferences = DarkRP.Services:Get("Preferences")
	local key = preferences and preferences:Get(KEY_PREFERENCE) or KEY_I

	return key ~= KEY_NONE and key or nil
end

local function isTyping()
	local focus = vgui.GetKeyboardFocus()

	return IsValid(focus) and focus:GetClassName() == TEXT_ENTRY_CLASS
end

local function contextKeyDown()
	local binding = input.LookupBinding(CONTEXT_BINDING)
	local key = binding and input.GetKeyCode(binding)

	return key ~= nil and key ~= KEY_NONE and input.IsKeyDown(key)
end

local function closeTransients()
	Inventory.Tooltip:Hide()
	Inventory.Drag:Stop()
end

local function watchKey(frame)
	local key = menuKey()
	local down = key ~= nil and input.IsKeyDown(key)

	if down and frame.keyWasDown == false and not isTyping() and not frame:IsClosing() then
		frame:Close()
	end

	frame.keyWasDown = down
end

function Window:IsOpen()
	return IsValid(self.frame) and not self.frame:IsClosing()
end

function Window:Close(rebuilding)
	if not IsValid(self.frame) then return end

	self.rebuilding = rebuilding == true
	self.frame:Close()
	self.rebuilding = false
end

function Window:Size(external)
	local slot = UI:Scale(WINDOW_SLOT)
	local padding = UI:Metric("padding")
	local width, height = Inventory:PanelSize(slot)
	local screenWidth, screenHeight = UI:ScreenSize()

	if external then
		local _, storageHeight = Inventory:StorageSize(slot, external.slots)

		height = height + storageHeight + UI:Scale(SECTION_GAP)
	end

	width = width + padding * 2
	height = height + padding * 2 + UI:Metric("headerHeight")

	return math.min(width, screenWidth * MAX_SCREEN), math.min(height, screenHeight * MAX_SCREEN)
end

function Window:AddStorage(frame, external)
	local slot = UI:Scale(WINDOW_SLOT)
	local _, storageHeight = Inventory:StorageSize(slot, external.slots)
	local storage = vgui.Create("DarkRP.InventoryStorage", frame)

	storage:Dock(TOP)
	storage:SetTall(storageHeight)
	storage:DockMargin(0, 0, 0, UI:Scale(SECTION_GAP))
	storage:SetView(external)

	return storage
end

function Window:Open()
	local own = Inventory:GetOwn()
	if not own then return false end

	self:Close(true)

	local external = Inventory:GetExternal()
	local frame = UI:Frame(L("inventory.title"), 0, 0, "bag")
	local width, height = self:Size(external)
	local think = frame.Think

	frame:SetSize(width, height)
	frame:Center()
	frame.keyWasDown = true
	frame.external = external and external.handle or nil

	frame.OnClose = function(closing)
		closeTransients()

		if closing.external and not self.rebuilding and Inventory:GetView(closing.external) then
			Inventory:RequestClose(closing.external)
		end
	end

	frame.Think = function(panel)
		think(panel)
		watchKey(panel)
	end

	if external then
		self:AddStorage(frame, external)
	end

	local root = vgui.Create("DarkRP.InventoryPanel", frame)
	local x, y = frame:GetPos()

	root:Dock(FILL)
	frame:SetPos(x, y + UI:Scale(RISE))
	frame:MoveTo(x, y, RISE_TIME, 0, RISE_EASE)
	self.frame = frame

	return true
end

function Window:Toggle()
	if self:IsOpen() then
		self:Close(false)
	else
		self:Open()
	end
end

function Inventory:OpenMenu()
	return Window:Open()
end

function Inventory:ToggleMenu()
	Window:Toggle()
end

function Context:Layout(panel)
	local screenWidth, screenHeight = UI:ScreenSize()
	local width, height = Inventory:PanelSize(UI:Scale(CONTEXT_SLOT), true)

	width = math.min(width, screenWidth * MAX_SCREEN)
	height = math.min(height, screenHeight * MAX_CONTEXT_HEIGHT)
	panel:SetSize(width, height)
	panel:SetSlideHome((screenWidth - width) * HALF, screenHeight - height - UI:Scale(CONTEXT_MARGIN))

	if not panel:IsVisible() then
		panel.slide = 0
		panel:UpdateSlide()
	end
end

function Context:Panel(ownPopup)
	if IsValid(self.panel) and self.panel.ownPopup ~= ownPopup then
		self.panel:Remove()
	end

	if IsValid(self.panel) then return self.panel end

	local panel = vgui.Create("DarkRP.InventoryPanel")

	panel:SetChrome(true)
	panel:SetShowTitle(true)
	panel:SetVisible(false)
	panel.slide = 0
	panel.slideTarget = 0
	panel.ownPopup = ownPopup
	self.panel = panel

	return panel
end

function Context:Show()
	if not Inventory:ContextEnabled() or not Inventory:GetOwn() then return end

	local sandboxOpen = IsValid(g_ContextMenu) and g_ContextMenu:IsVisible()
	local panel = self:Panel(not sandboxOpen)

	self:Layout(panel)

	if sandboxOpen then
		panel:SetParent(g_ContextMenu)
	else
		panel:MakePopup()
		panel:SetKeyboardInputEnabled(false)
	end

	panel:SlideIn()
	panel:MoveToFront()
end

function Context:Hide()
	local panel = self.panel
	if not IsValid(panel) or not panel:IsVisible() then return end

	if panel.ownPopup and isTyping() then return end
	if not panel.ownPopup and IsValid(g_ContextMenu) and g_ContextMenu:GetHangOpen() then return end

	if not panel.ownPopup then
		panel:SetParent(vgui.GetWorldPanel())
	end

	panel:SlideOut()
	closeTransients()
end

function Context:Remove()
	if IsValid(self.panel) then
		self.panel:Remove()
	end

	self.panel = nil
end

MODULE:Hook("OnContextMenuOpen", "show-inventory", function()
	Context.wanted = true

	timer.Simple(0, function()
		if Context.wanted then
			Context:Show()
		end
	end)
end)

MODULE:Hook("OnContextMenuClose", "hide-inventory", function()
	Context.wanted = false
	Context:Hide()
end)

MODULE:Hook("OnTextEntryLoseFocus", "hide-inventory", function(entry)
	local panel = Context.panel

	if not IsValid(panel) or not panel.ownPopup or not entry:HasParent(panel) then return end

	panel:SetKeyboardInputEnabled(false)

	if panel.slideTarget == 1 and not contextKeyDown() then
		Context:Hide()
	end
end)

MODULE:Hook("OnTextEntryGetFocus", "focus-inventory", function(entry)
	local panel = Context.panel

	if IsValid(panel) and panel.ownPopup and entry:HasParent(panel) then
		panel:SetKeyboardInputEnabled(true)
	end
end)

MODULE:Hook("OnPauseMenuShow", "close-inventory", function()
	if not Window:IsOpen() then return end

	Window:Close(false)

	return false
end)

MODULE:On("InventoryMenuRequested", "open-menu", function()
	Window:Open()
end)

MODULE:On("InventoryViewOpened", "show-storage", function(view)
	if not Inventory:IsOwnView(view) then
		Window:Open()
	end
end)

MODULE:On("InventoryViewClosed", "hide-storage", function(view)
	local frame = Window.frame

	if Window:IsOpen() and frame.external == view.handle then
		Window:Open()
	end
end)

MODULE:On("InterfaceRescaled", "rebuild-inventory", function()
	local wasOpen = Window:IsOpen()

	Context:Remove()

	if wasOpen then
		Window:Open()
	end
end)

concommand.Add(MENU_COMMAND, function() Window:Toggle() end)

concommand.Add(STORE_COMMAND, function()
	Inventory:RequestStore("")
end)

UI:OnKey("inventory", menuKey, function() Window:Toggle() end)

UI.Menu:RegisterTab(TAB_ID, {
	title = "inventory.menu_tab",
	icon = "bag",
	order = TAB_ORDER,
	build = function(parent)
		local root = vgui.Create("DarkRP.InventoryPanel", parent)

		root:Dock(FILL)
	end,
})

MODULE:OnUnload(function()
	Window:Close(true)
	Context:Remove()
	UI:RemoveKey("inventory")
	UI.Menu:RemoveTab(TAB_ID)
	concommand.Remove(MENU_COMMAND)
	concommand.Remove(STORE_COMMAND)
end)
