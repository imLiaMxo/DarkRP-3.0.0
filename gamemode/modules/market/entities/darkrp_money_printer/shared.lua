ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Money Printer"
ENT.Category = "DarkRP"
ENT.Spawnable = false
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Stored")
	self:NetworkVar("Bool", 0, "Burning")
end
