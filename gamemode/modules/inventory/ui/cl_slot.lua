local Inventory = DarkRP.Inventory

local UI = DarkRP.Services:Get("UI")
if not UI then return end

local Items = DarkRP.Items
local Models = Inventory.Models
local HOVER_SPEED = 14
local PRESS_SPEED = 22
local SPIN_SPEED = 120
local SPIN_RETURN = 6
local GHOST_SPIN = 70
local FULL_TURN = 360
local BASE_YAW = 60
local SWAY_ANGLE = 8
local SWAY_SPEED = 0.7
local SLOT_PHASE = 0.37
local DOUBLE_CLICK = 0.3
local MODEL_INSET = 0.06
local ICON_RATIO = 0.42
local STRIP_HEIGHT = 2
local WEAR_HEIGHT = 3
local LABEL_INSET = 5
local TINT_ALPHA = 8
local TINT_HOVER_ALPHA = 14
local DIMMED_ALPHA = 0.28
local DRAGGED_ALPHA = 0.3
local APPEAR_TIME = 0.4
local APPEAR_FROM = 0.8
local POP_TIME = 0.34
local POP_FROM = 0.7
local HOVER_GROWTH = 0.05
local PRESS_SHRINK = 0.08
local GHOST_ROOM = 1.4
local GHOST_LIFT = 0.12
local GHOST_SHADOW = 14
local PULSE_SPEED = 9
local PULSE_MIN = 140
local PULSE_MAX = 255
local BACK_OVERSHOOT = 1.70158
local THOUSAND = 1000
local MILLION = 1000000
local TENTHS = 10
local SLOT_FONT = "Caption"
local FALLBACK_ICON = "box"

local fillColor = Color(0, 0, 0)
local tintColor = Color(0, 0, 0)
local borderColor = Color(0, 0, 0)

local SLOT = {}

local function easeOut(fraction)
	local inverse = 1 - fraction

	return 1 - inverse * inverse * inverse
end

local function easeOutBack(fraction)
	local shifted = fraction - 1

	return 1 + (BACK_OVERSHOOT + 1) * shifted * shifted * shifted + BACK_OVERSHOOT * shifted * shifted
end

local function progress(start, duration)
	if not start then return 1 end

	return math.Clamp((SysTime() - start) / duration, 0, 1)
end

local function shorten(amount, unit, suffix)
	local tenths = math.floor(amount / unit * TENTHS) / TENTHS

	if tenths % 1 == 0 then return string.format("%d%s", tenths, suffix) end

	return string.format("%.1f%s", tenths, suffix)
end

function Inventory:FormatAmount(amount)
	if amount < THOUSAND then return tostring(amount) end
	if amount < MILLION then return shorten(amount, THOUSAND, "K") end

	return shorten(amount, MILLION, "M")
end

function SLOT:Init()
	self.slot = 0
	self.spin = 0
	self.hover = 0
	self.press = 0
	self.matches = true
	self.label = ""
	self.searchText = ""
end

function SLOT:SetSource(handle, slot)
	self.handle = handle
	self.slot = slot
	self:Refresh(true)
end

function SLOT:GetView()
	return Inventory:GetView(self.handle)
end

function SLOT:GetRecord()
	local view = Inventory:GetView(self.handle)

	return view and view.items[self.slot] or nil
end

function SLOT:SetGhost(record, size)
	self.ghost = true
	self.baseSize = size
	self.liftStart = SysTime()
	self:SetSize(size * GHOST_ROOM, size * GHOST_ROOM)
	self:SetDrawOnTop(true)
	self:SetMouseInputEnabled(false)
	self:Apply(record, true)
end

function SLOT:PlayAppear(delay)
	self.appearStart = SysTime() + delay
end

local function isArrival(old, record)
	if not old or old.item ~= record.item then return true end

	return record.amount > old.amount
end

function SLOT:Apply(record, quiet)
	local old = self.record

	self.record = record
	self:SetCursor(record and "hand" or "arrow")

	if not record then
		self.definition = nil
		self.model = nil
		Inventory.Tooltip:Hide(self)

		return
	end

	local definition = Items:Get(record.item)
	local rarity = Items:GetRarity(definition and definition.rarity)
	local model = definition and definition.model

	self.definition = definition
	self.rarityColor = rarity.color
	self.model = model and Models:CanDraw(model) and model or nil
	self.label = record.amount > 1 and Inventory:FormatAmount(record.amount) or ""
	self.worn = Inventory:IsWorn(record.durability, record.item)
	self.searchText = string.lower(Items:GetName(definition) .. " " .. (definition and Items:GetCategoryName(definition) or "") .. " " .. record.serial)

	if not quiet and isArrival(old, record) then
		self.popStart = SysTime()
	end

	self:ApplyQuery()
end

function SLOT:Refresh(quiet)
	self:Apply(self:GetRecord(), quiet)
end

function SLOT:ApplyQuery()
	local query = self.root and self.root.query or ""

	self.matches = query == "" or (self.record ~= nil and string.find(self.searchText, query, 1, true) ~= nil)
end

function SLOT:UpdateSpin(spinning)
	if spinning then
		self.spin = self.spin + FrameTime() * SPIN_SPEED

		return
	end

	self.spin = UI:Approach(self.spin, math.Round(self.spin / FULL_TURN) * FULL_TURN, SPIN_RETURN)
end

function SLOT:Think()
	if self.ghost then
		self.spin = self.spin + FrameTime() * GHOST_SPIN

		return
	end

	local record = self:GetRecord()

	if record ~= self.record then
		self:Apply(record)
	end

	local drag = Inventory.Drag:GetActive()
	local hovered = self:IsHovered()

	self.hover = UI:Approach(self.hover, hovered and 1 or 0, HOVER_SPEED)
	self.press = UI:Approach(self.press, Inventory.Drag:IsPressing(self) and 1 or 0, PRESS_SPEED)
	self.dragged = drag ~= nil and drag.source == self
	self.dropTarget = drag ~= nil and hovered and drag.source ~= self
	self:UpdateSpin(hovered and drag == nil and self.record ~= nil)

	if hovered and self.record and not drag then
		Inventory.Tooltip:Show(self)
	end
end

function SLOT:Activate()
	local view = self:GetView()
	if not view or not self.record then return end

	if Inventory:IsOwnView(view) then
		Inventory.Actions:Use(view, self.slot)
	else
		Inventory.Actions:Take(view, self.slot)
	end
end

function SLOT:OnMousePressed(code)
	if self.ghost or not self.record then return end

	if code == MOUSE_RIGHT then
		Inventory.Actions:OpenItemMenu(self)

		return
	end

	if code ~= MOUSE_LEFT then return end

	local now = SysTime()

	if self.lastClick and now - self.lastClick < DOUBLE_CLICK then
		self.lastClick = nil
		self:Activate()

		return
	end

	self.lastClick = now
	Inventory.Drag:Begin(self)
end

function SLOT:OnCursorEntered()
	if self.record and not Inventory.Drag:GetActive() then
		Inventory.Tooltip:Show(self)
	end
end

function SLOT:OnCursorExited()
	Inventory.Tooltip:Hide(self)
end

function SLOT:OnRemove()
	Inventory.Tooltip:Hide(self)
end

function SLOT:VisualScale()
	if self.ghost then return 1 + GHOST_LIFT * easeOutBack(progress(self.liftStart, POP_TIME)) end

	local appear = Lerp(easeOutBack(progress(self.appearStart, APPEAR_TIME)), APPEAR_FROM, 1)
	local pop = Lerp(easeOutBack(progress(self.popStart, POP_TIME)), POP_FROM, 1)

	return appear * pop * (1 + self.hover * HOVER_GROWTH - self.press * PRESS_SHRINK)
end

function SLOT:VisualAlpha()
	local alpha = easeOut(progress(self.appearStart, APPEAR_TIME))

	if not self.matches then
		alpha = alpha * DIMMED_ALPHA
	end

	if self.dragged then
		alpha = alpha * DRAGGED_ALPHA
	end

	return alpha
end

function SLOT:BorderColor()
	local colors = UI.colors

	if self.dropTarget then
		local pulse = (math.sin(SysTime() * PULSE_SPEED) + 1) / 2

		return UI:Tint(borderColor, colors.accent, Lerp(pulse, PULSE_MIN, PULSE_MAX))
	end

	return UI:Blend(borderColor, self.hover, colors.border, self.record and self.rarityColor or colors.borderHover)
end

function SLOT:PaintContents(x, y, size, alpha)
	if self.model then
		local inset = size * MODEL_INSET
		local screenX, screenY = self:LocalToScreen(x + inset, y + inset)
		local sway = math.sin(SysTime() * SWAY_SPEED + self.slot * SLOT_PHASE) * SWAY_ANGLE

		Models:Draw(self.model, screenX, screenY, size - inset * 2, size - inset * 2, BASE_YAW + sway + self.spin, alpha)

		return
	end

	UI:Icon(FALLBACK_ICON, x + size / 2, y + size / 2, size * ICON_RATIO, self.rarityColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function SLOT:PaintLabels(x, y, size)
	local colors = UI.colors
	local inset = UI:Scale(LABEL_INSET)
	local strip = UI:Scale(STRIP_HEIGHT)

	if self.label ~= "" then
		UI:ShadowText(self.label, SLOT_FONT, x + size - inset, y + size - inset - strip, colors.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	end

	if not self.worn then return end

	local definition = self.definition
	local fraction = math.Clamp(self.record.durability / definition.maxDurability, 0, 1)
	local height = UI:Scale(WEAR_HEIGHT)

	UI:Bar(x + inset, y + inset, size - inset * 2, height, fraction, fraction > 0 and colors.warning or colors.danger, colors.sunken)
end

function SLOT:PaintSlot(x, y, size, alpha)
	local colors = UI.colors
	local radius = UI:Metric("radius")
	local filled = self.record ~= nil

	UI:Box(x, y, size, size, UI:Blend(fillColor, self.hover, filled and colors.raised or colors.surface, colors.hover), radius)

	if filled then
		local strip = UI:Scale(STRIP_HEIGHT)

		UI:Box(x, y, size, size, UI:Tint(tintColor, self.rarityColor, TINT_ALPHA + TINT_HOVER_ALPHA * self.hover), radius)
		self:PaintContents(x, y, size, alpha)
		UI:BoxEx(x, y + size - strip, size, strip, self.rarityColor, 0, 0, radius, radius)
	end

	UI:Outline(x, y, size, size, self:BorderColor(), radius)

	if filled then
		self:PaintLabels(x, y, size)
	end
end

function SLOT:Paint(width, height)
	local size = (self.baseSize or width) * self:VisualScale()
	local x, y = (width - size) / 2, (height - size) / 2
	local previous = surface.GetAlphaMultiplier()
	local alpha = previous * self:VisualAlpha()

	if alpha <= 0 then return true end

	local clipping = DisableClipping(true)

	if self.ghost then
		UI:Shadow(x, y, size, size, UI:Metric("radius"), UI:Scale(GHOST_SHADOW))
	end

	surface.SetAlphaMultiplier(alpha)
	self:PaintSlot(x, y, size, alpha)
	surface.SetAlphaMultiplier(previous)
	DisableClipping(clipping)

	return true
end

vgui.Register("DarkRP.InventorySlot", SLOT, "Panel")
