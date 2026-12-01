local UI = DarkRP.UI

local surface = surface
local ICON_PATH = "darkrp/icons/%s.png"
local ICON_FLAGS = "smooth mips"

UI.icons = UI.icons or {}

function UI:RegisterIcon(name, path)
	local material = Material(path, ICON_FLAGS)

	self.icons[name] = not material:IsError() and material or false
end

function UI:IconMaterial(name)
	local cached = self.icons[name]
	if cached ~= nil then return cached end

	self:RegisterIcon(name, string.format(ICON_PATH, name))

	return self.icons[name]
end

function UI:Icon(name, x, y, size, color, alignX, alignY)
	local material = self:IconMaterial(name)
	if not material then return end

	if alignX == TEXT_ALIGN_CENTER then
		x = x - size / 2
	elseif alignX == TEXT_ALIGN_RIGHT then
		x = x - size
	end

	if alignY == TEXT_ALIGN_CENTER then
		y = y - size / 2
	elseif alignY == TEXT_ALIGN_BOTTOM then
		y = y - size
	end

	surface.SetDrawColor(color or self.colors.text)
	surface.SetMaterial(material)
	surface.DrawTexturedRect(x, y, size, size)
end
