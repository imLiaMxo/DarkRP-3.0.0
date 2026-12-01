local Legacy = DarkRP.Legacy

local Config = DarkRP.Config
local Compat = DarkRP.Compat
local Prices = DarkRP.Economy.Prices
local FULL_PERCENT = 100
local ACCESS_LEVEL = 4

local DIRECT = {
	startingmoney = "economy.startingMoney",
	paydelay = "jobs.paydayInterval",
	changejobtime = "jobs.changeCooldown",
	DefaultWeapons = "jobs.defaultWeapons",
	maxdoors = "property.maxDoors",
	jailtimer = "police.arrestTime",
	wantedtime = "police.wantedTime",
	searchtime = "police.warrantTime",
	lockdowndelay = "police.lockdownCooldown",
	talkDistance = "chat.range.talk",
	whisperDistance = "chat.range.whisper",
	yellDistance = "chat.range.yell",
	ooc = "chat.ooc.enabled",
	voiceDistance = "voice.range.talk",
	voiceradius = "voice.proximity",
	allowrpnames = "players.customNames",
	currency = "currency.symbol",
	currencyThousandSeparator = "currency.thousands",
	maxlaws = "police.maxLaws",
}

local SETTERS = {}

function SETTERS.currencyLeft(value)
	Config:Set("currency.symbolAfter", not value)
end

function SETTERS.dropmoneyondeath(value)
	Config:Set("economy.deathDropPercent", value and FULL_PERCENT or 0)
end

function SETTERS.doorcost(value)
	Prices:Define("property:door", value, {category = "property"})
end

function SETTERS.vehiclecost(value)
	Prices:Define("property:vehicle", value, {category = "property"})
end

local raw = Legacy.rawConfig or {DisabledCustomModules = {}}

Legacy.rawConfig = raw

local proxy = setmetatable({}, {
	__index = function(_, key)
		local mapped = DIRECT[key]

		if mapped and Config:GetDefinition(mapped) then return Config:Get(mapped) end

		return raw[key]
	end,
	__newindex = function(_, key, value)
		raw[key] = value

		local mapped = DIRECT[key]

		if mapped then
			Compat:Deprecated("GM.Config." .. key, "DarkRP.Config:Set(\"" .. mapped .. "\", ...)", ACCESS_LEVEL)
			Config:Set(mapped, value)

			return
		end

		local setter = SETTERS[key]
		if not setter then return end

		Compat:Deprecated("GM.Config." .. key, "DarkRP.Config", ACCESS_LEVEL)
		setter(value)
	end,
})

Legacy.config = proxy

function Legacy:InstallConfig()
	local gamemode = GM or GAMEMODE
	if not gamemode then return end

	gamemode.Config = proxy
end

Legacy:InstallConfig()
