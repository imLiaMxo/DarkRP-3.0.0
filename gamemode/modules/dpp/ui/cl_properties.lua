local MODULE = DarkRP.Modules:Get("dpp")

local L = DarkRP.L
local Permissions = DarkRP.Permissions
local PROPERTY = "dpp_block_model"
local PROPERTY_ORDER = 2100
local PROPERTY_ICON = "icon16/cross.png"

properties.Add(PROPERTY, {
	MenuLabel = L("dpp.property.block"),
	Order = PROPERTY_ORDER,
	MenuIcon = PROPERTY_ICON,
	Filter = function(_, entity, ply)
		if not IsValid(entity) or entity:IsPlayer() or (entity:GetModel() or "") == "" then return false end

		return Permissions:Has(ply, "dpp.manage")
	end,
	Action = function(_, entity)
		RunConsoleCommand("darkrp", "blockmodel", entity:GetModel())
	end,
})

MODULE:OnUnload(function()
	properties.List[PROPERTY] = nil
end)
