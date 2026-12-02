local MODULE = DarkRP.Modules:Get("rules")

local Config = DarkRP.Config
local EYES_ATTACHMENT = "eyes"
local FIRST_PERSON = "firstperson"
local BLACK = "black"

local mode = "default"
local view = {}

MODULE:Hook("CalcView", "death-view", function(ply, _, _, fov)
	if mode ~= FIRST_PERSON or ply:Alive() then return end

	local ragdoll = ply:GetRagdollEntity()
	if not IsValid(ragdoll) then return end

	local eyes = ragdoll:GetAttachment(ragdoll:LookupAttachment(EYES_ATTACHMENT))
	if not eyes then return end

	view.origin = eyes.Pos
	view.angles = eyes.Ang
	view.fov = fov

	return view
end)

MODULE:Hook("HUDPaintBackground", "black-death-screen", function()
	if mode ~= BLACK or LocalPlayer():Alive() then return end

	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, ScrW(), ScrH())
end)

Config:Bind("rules.deathView", "rules/death-view", function(value)
	mode = value
end)
