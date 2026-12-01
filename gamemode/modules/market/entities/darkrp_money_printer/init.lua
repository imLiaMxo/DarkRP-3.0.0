local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local Controller = DarkRP.Controller
local PRINTER_MODEL = "models/props_c17/consolebox01a.mdl"
local PRINT_SOUND = "ambient/levels/labs/equipment_printer_loop1.wav"
local PERCENT = 100
local USE_COOLDOWN = 1
local BLAST_RADIUS = 120
local BLAST_DAMAGE = 60

local function tick(printer)
	printer:Cycle()
end

function ENT:Initialize()
	self:SetModel(PRINTER_MODEL)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)
	self:SetMaxHealth(Config:Get("market.printerHealth"))
	self:SetHealth(Config:Get("market.printerHealth"))
	self.nextUse = 0
	Controller:Register(self, Config:Get("market.printerInterval"), tick)

	local physics = self:GetPhysicsObject()

	if IsValid(physics) then
		physics:Wake()
	end
end

function ENT:SetBuyer(ply)
	self.buyer = ply:SteamID64()
end

function ENT:Overheat()
	self:SetBurning(true)
	self:Ignite(Config:Get("market.printerBurnTime"))
	Controller:Register(self, Config:Get("market.printerBurnTime"), function(printer) printer:Destroy() end)
	Events:Emit("PrinterOverheated", self)
end

function ENT:Cycle()
	local overheats = math.random() * PERCENT < Config:Get("market.printerOverheatChance")

	if overheats then
		self:Overheat()

		return
	end

	local capacity = Currency:ToMinor(Config:Get("market.printerCapacity"))
	local produced = Currency:ToMinor(Config:Get("market.printerAmount"))

	self:SetStored(math.min(self:GetStored() + produced, capacity))
	self:EmitSound(PRINT_SOUND)
	Controller:SetInterval(self, Config:Get("market.printerInterval"))
end

function ENT:Use(activator)
	if not activator:IsPlayer() or self.nextUse > CurTime() then return end

	self.nextUse = CurTime() + USE_COOLDOWN

	local stored = self:GetStored()

	if stored <= 0 then
		Commands:Reply(activator, "info", "market.printer_empty")

		return
	end

	local ok, problem = Economy:Post({
		to = Economy:GetWallet(activator),
		amount = stored,
		reason = "printer",
		source = "market",
		actor = activator,
	})

	if not ok then
		Commands:Reply(activator, "error", problem)

		return
	end

	self:SetStored(0)
	Events:Emit("PlayerCollectedPrinter", activator, self, Currency:ToMajor(stored))
end

function ENT:Destroy(attacker)
	if self.destroyed then return end

	self.destroyed = true
	util.BlastDamage(self, self, self:GetPos(), BLAST_RADIUS, BLAST_DAMAGE)
	Events:Emit("PrinterDestroyed", self, attacker)
	self:Remove()
end

function ENT:Reward(attacker)
	local police = DarkRP.Services:Get("Police")
	local reward = Config:Get("market.printerSeizeReward")
	local eligible = police and IsValid(attacker) and attacker:IsPlayer() and police:IsOfficer(attacker)

	if not eligible or reward <= 0 then return end

	local ok = Economy:AddMoney(attacker, reward, {reason = "printer_seized", source = "market"})
	if not ok then return end

	Commands:Reply(attacker, "success", "market.printer_seized", Currency:FormatMajor(reward))
end

function ENT:OnTakeDamage(damage)
	if self.destroyed then return end

	self:SetHealth(self:Health() - damage:GetDamage())

	if self:Health() > 0 then return end

	local attacker = damage:GetAttacker()

	self:Reward(attacker)
	self:Destroy(attacker)
end

function ENT:OnRemove()
	Controller:Unregister(self)
	self:StopSound(PRINT_SOUND)
end

function ENT:GetInspectData()
	return {
		stored = Currency:Format(self:GetStored()),
		buyer = self.buyer or "",
		burning = tostring(self:GetBurning()),
	}
end
