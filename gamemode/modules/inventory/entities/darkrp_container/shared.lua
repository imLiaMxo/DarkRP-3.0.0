ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Storage Container"
ENT.Category = "DarkRP"
ENT.Spawnable = false
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Locked")
end
