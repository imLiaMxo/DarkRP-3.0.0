local MODULE = DarkRP.Modules:Get("hud")
local HUD = MODULE:Service("HUD")

local UI = DarkRP.UI
local LocalPlayer = LocalPlayer
local IsValid = IsValid
local DEFAULT_ORDER = 100
local ENABLED_PREFERENCE = "hud.enabled"

HUD.elements = HUD.elements or {}
HUD.sorted = HUD.sorted or {}
HUD.hidden = HUD.hidden or {
	CHudHealth = true,
	CHudBattery = true,
	CHudSuitPower = true,
}

local function reportElementError(err)
	ErrorNoHaltWithStack(err)
end

local function byOrder(left, right)
	if left.order ~= right.order then return left.order < right.order end

	return left.id < right.id
end

function HUD:Rebuild()
	local sorted = {}

	for _, element in pairs(self.elements) do
		sorted[#sorted + 1] = element
	end

	table.sort(sorted, byOrder)
	self.sorted = sorted
end

function HUD:Register(id, element)
	element.id = id
	element.order = element.order or DEFAULT_ORDER
	self.elements[id] = element
	self:Rebuild()
end

function HUD:Remove(id)
	self.elements[id] = nil
	self:Rebuild()
end

function HUD:Hide(name)
	self.hidden[name] = true
end

function HUD:Show(name)
	self.hidden[name] = nil
end

function HUD:IsEnabled()
	local preferences = DarkRP.Services:Get("Preferences")
	if not preferences then return true end

	return preferences:Get(ENABLED_PREFERENCE) ~= false
end

MODULE:Hook("HUDShouldDraw", "hide-default-elements", function(name)
	if HUD.hidden[name] then return false end
end)

MODULE:Hook("HUDPaint", "draw-elements", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not HUD:IsEnabled() then return end

	local width, height = UI:ScreenSize()
	local sorted = HUD.sorted

	for i = 1, #sorted do
		local element = sorted[i]

		if not element.shouldDraw or element.shouldDraw(ply) then
			xpcall(element.draw, reportElementError, ply, width, height)
		end
	end
end)
