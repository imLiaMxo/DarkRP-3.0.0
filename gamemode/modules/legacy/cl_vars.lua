local MODULE = DarkRP.Modules:Get("legacy")
local Legacy = DarkRP.Legacy

MODULE:Receive("legacy/var", function(index, values)
	for name, value in pairs(values) do
		Legacy:StoreVar(index, name, value)
	end
end)
