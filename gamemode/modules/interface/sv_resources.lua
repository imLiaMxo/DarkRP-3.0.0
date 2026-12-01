local MODULE = DarkRP.Modules:Get("interface")

local Config = DarkRP.Config
local MATERIAL_ROOT = "materials/darkrp/"
local FOLDERS = {"icons/", "gradients/"}
local FILE_PATTERN = "*.png"

MODULE:On("Loaded", "interface/queue-materials", function()
	if not Config:Get("interface.downloadIcons") then return end

	for _, folder in ipairs(FOLDERS) do
		local path = MATERIAL_ROOT .. folder

		for _, name in ipairs(file.Find(path .. FILE_PATTERN, "GAME") or {}) do
			resource.AddSingleFile(path .. name)
		end
	end
end)
