local Lang = DarkRP.Lang or {}

DarkRP.Lang = Lang

local Net = DarkRP.Net
local Log = DarkRP.Log
local FALLBACK_LANGUAGE = "en"

Lang.phrases = Lang.phrases or {}
Lang.active = Lang.active or FALLBACK_LANGUAGE

function Lang:Add(language, phrases)
	local bucket = self.phrases[language] or {}

	self.phrases[language] = bucket

	for key, text in pairs(phrases) do
		bucket[key] = text
		Net:Intern(key)
	end
end

function Lang:SetActive(language)
	self.active = self.phrases[language] and language or FALLBACK_LANGUAGE
end

function Lang:Languages()
	local languages = {}

	for language in SortedPairs(self.phrases) do
		languages[#languages + 1] = language
	end

	return languages
end

function Lang:Raw(key)
	local active = self.phrases[self.active]
	local text = active and active[key]
	if text then return text end

	local fallback = self.phrases[FALLBACK_LANGUAGE]

	return fallback and fallback[key]
end

function Lang:Has(key)
	return self:Raw(key) ~= nil
end

function Lang:Get(key, ...)
	local text = self:Raw(key)

	if not text then return key end
	if select("#", ...) == 0 then return text end

	local ok, formatted = pcall(string.format, text, ...)

	if not ok then
		Log:Warn("lang", "phrase '%s' could not be formatted: %s", key, formatted)

		return text
	end

	return formatted
end

function DarkRP.L(key, ...)
	return Lang:Get(key, ...)
end
