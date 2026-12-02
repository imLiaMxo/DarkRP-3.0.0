local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local UI = DarkRP.Services:Get("UI")
if not UI then return end

local Drag = Inventory.Drag or {panels = setmetatable({}, {__mode = "k"})}

Inventory.Drag = Drag

local THRESHOLD = 6
local FOLLOW_SPEED = 26
local GHOST_FADE = 0.14
local HALF = 0.5

function Inventory:IsShown(panel)
	while IsValid(panel) do
		if not panel:IsVisible() then return false end

		panel = panel:GetParent()
	end

	return true
end

function Drag:Register(panel)
	self.panels[panel] = true
end

function Drag:GetActive()
	local current = self.current

	return current and current.active and current or nil
end

function Drag:IsPressing(slot)
	local current = self.current

	return current ~= nil and not current.active and current.source == slot
end

function Drag:Begin(slot)
	local x, y = input.GetCursorPos()

	self.current = {source = slot, handle = slot.handle, slot = slot.slot, startX = x, startY = y, active = false}
end

function Drag:FindTarget(x, y)
	for panel in pairs(self.panels) do
		local kind, value

		if IsValid(panel) and Inventory:IsShown(panel) then
			kind, value = panel:GetDropTarget(x, y)
		end

		if kind then return kind, value end
	end
end

local function isOverWorld()
	local hovered = vgui.GetHoveredPanel()

	return not IsValid(hovered) or hovered == vgui.GetWorldPanel() or hovered == g_ContextMenu
end

local function dropsOutside()
	local preferences = DarkRP.Services:Get("Preferences")

	return not preferences or preferences:Get("inventory.dragToDrop") ~= false
end

function Drag:Stop()
	local current = self.current
	local ghost = current and current.ghost

	self.current = nil

	if IsValid(ghost) then
		ghost:AlphaTo(0, GHOST_FADE, 0, function()
			if IsValid(ghost) then
				ghost:Remove()
			end
		end)
	end

	return current
end

function Drag:Drop(current)
	local x, y = input.GetCursorPos()
	local kind, value = self:FindTarget(x, y)
	local view = Inventory:GetView(current.handle)

	if not view or not view.items[current.slot] then return end

	if kind == "slot" then
		Inventory.Actions:MoveTo(view, current.slot, value)
	elseif kind == "bag" then
		Inventory.Actions:MoveToBag(view, current.slot, value)
	elseif not kind and isOverWorld() and dropsOutside() and Inventory:IsOwnView(view) then
		Inventory.Actions:Drop(view, current.slot, 0)
	end
end

function Drag:Activate()
	local current = self.current
	local record = current.source:GetRecord()

	if not record then
		self:Stop()

		return
	end

	local ghost = vgui.Create("DarkRP.InventorySlot")
	local x, y = input.GetCursorPos()

	ghost:SetGhost(record, current.source:GetWide())
	ghost:SetPos(x - ghost:GetWide() * HALF, y - ghost:GetTall() * HALF)
	current.followX, current.followY = ghost:GetPos()
	current.ghost = ghost
	current.active = true
	Inventory.Tooltip:Hide()
end

function Drag:Follow()
	local current = self.current
	local ghost = current.ghost
	local x, y = input.GetCursorPos()

	if not IsValid(ghost) then return end

	current.followX = UI:Approach(current.followX, x - ghost:GetWide() * HALF, FOLLOW_SPEED)
	current.followY = UI:Approach(current.followY, y - ghost:GetTall() * HALF, FOLLOW_SPEED)
	ghost:SetPos(current.followX, current.followY)
end

function Drag:Update()
	local current = self.current
	if not current then return end

	if not IsValid(current.source) or not Inventory:IsShown(current.source) then
		self:Stop()

		return
	end

	if not input.IsMouseDown(MOUSE_LEFT) then
		self:Stop()

		if current.active then
			self:Drop(current)
		end

		return
	end

	if current.active then
		self:Follow()

		return
	end

	local x, y = input.GetCursorPos()

	if math.abs(x - current.startX) + math.abs(y - current.startY) >= UI:Scale(THRESHOLD) then
		self:Activate()
	end
end

MODULE:Hook("Think", "drag-items", function()
	Drag:Update()
end)

MODULE:OnUnload(function()
	Drag:Stop()
end)
