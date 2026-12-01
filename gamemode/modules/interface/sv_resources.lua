local MODULE = DarkRP.Modules:Get("interface")

local Config = DarkRP.Config
local ICON_FOLDER = "materials/darkrp/icons/"
local ICON_PATTERN = "*.png"

MODULE:On("Loaded", "interface/queue-icons", function()
	if not Config:Get("interface.downloadIcons") then return end

	for _, name in ipairs(file.Find(ICON_FOLDER .. ICON_PATTERN, "GAME") or {}) do
		resource.AddSingleFile(ICON_FOLDER .. name)
	end
end)
