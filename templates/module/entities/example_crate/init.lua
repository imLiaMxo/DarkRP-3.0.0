local CRATE_MODEL = "models/props_junk/wood_crate001a.mdl"

function ENT:Initialize()
	self:SetModel(CRATE_MODEL)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)
end

function ENT:Use(activator)
	if not activator:IsPlayer() then return end

	DarkRP.Example:Request(activator, self)
end
