local DISABLED_MODULES = {
}

for _, id in ipairs(DISABLED_MODULES) do
	DarkRP.Modules:Disable(id)
end
