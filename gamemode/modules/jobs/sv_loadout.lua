local MODULE = DarkRP.Modules:Get("jobs")
local Jobs = DarkRP.Jobs

local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local EMPTY = {}

local STOCK_WEAPONS = {
	weapon_physgun = true,
	weapon_physcannon = true,
	weapon_crowbar = true,
	weapon_stunstick = true,
	weapon_pistol = true,
	weapon_357 = true,
	weapon_smg1 = true,
	weapon_ar2 = true,
	weapon_shotgun = true,
	weapon_crossbow = true,
	weapon_frag = true,
	weapon_rpg = true,
	weapon_slam = true,
	weapon_bugbait = true,
	weapon_fists = true,
	weapon_medkit = true,
	gmod_tool = true,
	gmod_camera = true,
}

Jobs.reportedWeapons = Jobs.reportedWeapons or {}

function Jobs:IsWeaponAvailable(class)
	return STOCK_WEAPONS[class] == true or weapons.GetStored(class) ~= nil
end

function Jobs:GiveWeapon(ply, class)
	if self:IsWeaponAvailable(class) then
		ply:Give(class)

		return true
	end

	if not self.reportedWeapons[class] then
		self.reportedWeapons[class] = true
		MODULE:Debug("weapon '%s' is not registered and was skipped", class)
	end

	return false
end

function Jobs:IsLoadoutWeapon(ply, class)
	local job = self:Of(ply)

	for _, default in ipairs(Config:Get("jobs.defaultWeapons")) do
		if default == class then return true end
	end

	for _, issued in ipairs(job and job.weapons or EMPTY) do
		if issued == class then return true end
	end

	return false
end

function Jobs:Equip(ply, strip)
	local job = self:Of(ply)
	if not job then return end

	if strip then
		Events:Emit("PlayerLosingWeapons", ply, "loadout")
		ply:StripWeapons()
		ply:StripAmmo()
	end

	if job.loadout and job.loadout(ply, job) == true then return end

	for _, class in ipairs(Config:Get("jobs.defaultWeapons")) do
		self:GiveWeapon(ply, class)
	end

	for _, class in ipairs(job.weapons) do
		self:GiveWeapon(ply, class)
	end

	for ammoType, amount in pairs(job.ammo or {}) do
		ply:GiveAmmo(amount, ammoType, true)
	end

	Events:Emit("PlayerJobLoadout", ply, job)
end

function Jobs:ModelFor(ply, job)
	local preferred = self:StateOf(ply).models[job.id]

	return job.models[preferred] or job.models[1]
end

function Jobs:ApplyModel(ply)
	local job = self:Of(ply)
	if not job then return end

	local model = Events:Reduce("ModifyJobModel", self:ModelFor(ply, job), ply, job)

	ply:SetModel(model)
	ply:SetupHands()
end

MODULE:Hook("PlayerLoadout", "equip-job", function(ply)
	Jobs:Equip(ply, false)

	return true
end)

MODULE:Hook("PlayerSetModel", "apply-job-model", function(ply)
	Jobs:ApplyModel(ply)

	return true
end)

MODULE:Hook("PlayerDeath", "reset-job-on-death", function(victim)
	local job = Jobs.byTeam[victim:Team()]
	local default = Jobs:GetDefault()

	if not job or not job.resetOnDeath or job == default or not Config:Get("jobs.resetOnDeath") then return end

	Jobs:Assign(victim, default, {silent = true, force = true})
	Commands:Reply(victim, "warning", "jobs.reset_on_death", job.name)
	Events:Emit("PlayerLostJobOnDeath", victim, job)
end)
