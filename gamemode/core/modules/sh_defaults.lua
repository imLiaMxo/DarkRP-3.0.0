local Defaults = DarkRP.Defaults or {}

DarkRP.Defaults = Defaults

Defaults.disabled = Defaults.disabled or {modules = {}}
DarkRP.disabledDefaults = Defaults.disabled

function Defaults:Disable(kind, id)
	self.disabled[kind] = self.disabled[kind] or {}
	self.disabled[kind][id] = true
end

function Defaults:Enable(kind, id)
	local bucket = self.disabled[kind]
	if not bucket then return end

	bucket[id] = nil
end

function Defaults:IsDisabled(kind, id)
	local bucket = self.disabled[kind]

	return bucket ~= nil and bucket[id] == true
end
