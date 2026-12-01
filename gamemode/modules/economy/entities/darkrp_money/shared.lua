ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Cash"
ENT.Category = "DarkRP"
ENT.Spawnable = false
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Label")
end
