local MODULE = DarkRP.Modules:Get("economy")
local Currency = MODULE:Service("Currency")

local Config = DarkRP.Config
local Util = DarkRP.Util
local GROUP_SIZE = 3
local DECIMAL_BASE = 10
local MAX_MINOR = 2 ^ 50
local HALF = 0.5
local NUMBER_PATTERN = "^(-?%d*%.?%d+)([kKmM]?)$"
local MULTIPLIERS = {k = 1000, m = 1000000}

local settings = {
	symbol = "£",
	symbolAfter = false,
	thousands = ",",
	decimalMark = ".",
	decimals = 2,
	scale = 100,
}

Currency.MAX_MINOR = MAX_MINOR

local function groupThousands(digits, separator)
	if separator == "" then return digits end

	local groups = {}
	local leading = #digits % GROUP_SIZE

	if leading > 0 then
		groups[1] = string.sub(digits, 1, leading)
	end

	for start = leading + 1, #digits, GROUP_SIZE do
		groups[#groups + 1] = string.sub(digits, start, start + GROUP_SIZE - 1)
	end

	return table.concat(groups, separator)
end

function Currency:Scale()
	return settings.scale
end

function Currency:Decimals()
	return settings.decimals
end

function Currency:Symbol()
	return settings.symbol
end

function Currency:ToMinor(major)
	if not isnumber(major) or not Util.IsFinite(major) then return nil end

	return math.floor(major * settings.scale + HALF)
end

function Currency:ToMajor(minor)
	return minor / settings.scale
end

function Currency:IsValidAmount(minor)
	return isnumber(minor) and minor % 1 == 0 and minor > 0 and minor <= MAX_MINOR
end

function Currency:Format(minor)
	local absolute = math.abs(minor)
	local whole = math.floor(absolute / settings.scale)
	local text = groupThousands(string.format("%.0f", whole), settings.thousands)

	if settings.decimals > 0 then
		local fraction = absolute - whole * settings.scale

		text = text .. settings.decimalMark .. string.format("%0" .. settings.decimals .. "d", fraction)
	end

	text = settings.symbolAfter and (text .. settings.symbol) or (settings.symbol .. text)

	return minor < 0 and ("-" .. text) or text
end

function Currency:FormatMajor(major)
	return self:Format(self:ToMinor(major) or 0)
end

function Currency:Parse(text)
	if isnumber(text) then return self:ToMinor(text) end
	if not isstring(text) then return nil end

	local cleaned = string.Replace(string.Trim(text), settings.symbol, "")

	if settings.thousands ~= "" then
		cleaned = string.Replace(cleaned, settings.thousands, "")
	end

	if settings.decimalMark ~= "." then
		cleaned = string.Replace(cleaned, settings.decimalMark, ".")
	end

	local digits, suffix = string.match(cleaned, NUMBER_PATTERN)
	local value = tonumber(digits)
	if not value then return nil end

	return self:ToMinor(value * (MULTIPLIERS[string.lower(suffix)] or 1))
end

local function bind(key, field)
	Config:Bind("currency." .. key, "economy/currency-" .. key, function(value)
		settings[field] = value
		settings.scale = DECIMAL_BASE ^ settings.decimals
	end)
end

bind("symbol", "symbol")
bind("symbolAfter", "symbolAfter")
bind("thousands", "thousands")
bind("decimalMark", "decimalMark")
bind("decimals", "decimals")
