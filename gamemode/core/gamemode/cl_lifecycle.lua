local Net = DarkRP.Net

local Lang = DarkRP.Lang
local Config = DarkRP.Config
local LANGUAGE_CONVAR = "gmod_language"

local function applyLanguage()
	local preferred = GetConVar(LANGUAGE_CONVAR):GetString()

	if Lang.phrases[preferred] then
		Lang:SetActive(preferred)

		return
	end

	Lang:SetActive(Config:Get("core.language"))
end

Config:Watch("core.language", "core/language", applyLanguage)

hook.Add("InitPostEntity", "darkrp/core/announce-ready", function()
	applyLanguage()
	Net:SendToServer("core/ready")
end)
