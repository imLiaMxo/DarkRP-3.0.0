local MODULE = DarkRP.Modules:Get("jobs")
local Jobs = DarkRP.Jobs

local Vars = DarkRP.Vars
local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local Util = DarkRP.Util
local ISSUER_FLAGS = {"mayor", "chief", "police"}

function Jobs:LicenseIssuers()
	for _, flag in ipairs(ISSUER_FLAGS) do
		local holders = self:WithFlag(flag)

		if #holders > 0 then return holders, flag end
	end

	return {}
end

function Jobs:CanGrantLicense(ply)
	if Permissions:Has(ply, "jobs.manage") then return true end

	local _, flag = self:LicenseIssuers()

	return flag ~= nil and self:HasFlag(ply, flag)
end

function Jobs:SetLicense(ply, granted, actor)
	local job = self:Of(ply)

	self:StateOf(ply).grantedLicense = granted
	Vars:Set(ply, "license", granted or (job ~= nil and job.license == true))
	Events:Emit("PlayerLicenseChanged", ply, granted, actor)

	if not actor then return end

	Events:Emit("Audit", "jobs", granted and "license_granted" or "license_revoked", {actor = actor, target = ply})
end

function Jobs:LicenseTarget(ply, named)
	local range = Config:Get("jobs.licenseRange")
	local target = named or Util.EyeTrace(ply, range).Entity

	if not IsValid(target) or not target:IsPlayer() or target == ply then return nil, "core.invalid_target" end
	if ply:GetPos():DistToSqr(target:GetPos()) > range * range then return nil, "core.too_far" end

	return target
end

local function licenseCommand(name, description, granted, alreadyPhrase, actorPhrase, targetPhrase)
	MODULE:Command(name, {
		description = description,
		playerOnly = true,
		cooldown = 1,
		args = {{name = "target", type = "player", optional = true}},
		run = function(ply, args)
			if not Jobs:CanGrantLicense(ply) then
				Commands:Reply(ply, "error", "jobs.license_denied")

				return
			end

			local target, problem = Jobs:LicenseTarget(ply, args.target)

			if not target then
				Commands:Reply(ply, "error", problem)

				return
			end

			if Jobs:StateOf(target).grantedLicense == granted then
				Commands:Reply(ply, "error", alreadyPhrase, target:Nick())

				return
			end

			local allowed, reason = Events:Query("CanSetLicense", ply, target, granted)

			if allowed == false then
				Commands:Reply(ply, "error", reason or "jobs.license_denied")

				return
			end

			Jobs:SetLicense(target, granted, ply)
			Commands:Reply(ply, "success", actorPhrase, target:Nick())
			Commands:Reply(target, granted and "success" or "warning", targetPhrase, ply:Nick())
		end,
	})
end

licenseCommand(
	"givelicense",
	"Give a gun licence to a player.",
	true,
	"jobs.license_has",
	"jobs.license_given",
	"jobs.license_received"
)

licenseCommand(
	"revokelicense",
	"Take a gun licence away from a player.",
	false,
	"jobs.license_none",
	"jobs.license_revoked",
	"jobs.license_lost"
)

local function staffLicenseCommand(name, description, granted, actorPhrase, targetPhrase)
	MODULE:Command(name, {
		description = description,
		permission = "jobs.manage",
		audit = true,
		args = {{name = "target", type = "player"}},
		run = function(actor, args)
			local target = args.target

			Jobs:SetLicense(target, granted, IsValid(actor) and actor or nil)
			Commands:Reply(actor, "success", actorPhrase, target:Nick())

			if target ~= actor then
				Commands:Reply(target, granted and "success" or "warning", targetPhrase)
			end
		end,
	})
end

staffLicenseCommand(
	"setlicense",
	"Give a player a gun licence from anywhere.",
	true,
	"jobs.license_set",
	"jobs.license_set_notice"
)

staffLicenseCommand(
	"unsetlicense",
	"Take a player's gun licence from anywhere.",
	false,
	"jobs.license_unset",
	"jobs.license_unset_notice"
)
