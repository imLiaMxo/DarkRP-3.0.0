local Version = {}

DarkRP.Version = Version

DarkRP.API = {
	name = "DarkRP",
	version = "3.0.0",
}

local VERSION_PATTERN = "^v?(%d+)%.?(%d*)%.?(%d*)"
local COMPARATOR_PATTERN = "^([<>=~^]*)(.+)$"
local SEGMENTS = 3

local OPERATORS = {
	[">="] = function(order) return order >= 0 end,
	["<="] = function(order) return order <= 0 end,
	[">"] = function(order) return order > 0 end,
	["<"] = function(order) return order < 0 end,
	["="] = function(order) return order == 0 end,
	[""] = function(order) return order == 0 end,
}

function Version.Parse(text)
	local major, minor, patch = string.match(tostring(text), VERSION_PATTERN)
	if not major then return end

	return {tonumber(major), tonumber(minor) or 0, tonumber(patch) or 0}
end

function Version.Compare(left, right)
	local first, second = Version.Parse(left), Version.Parse(right)
	if not first or not second then return end

	for i = 1, SEGMENTS do
		if first[i] ~= second[i] then return first[i] < second[i] and -1 or 1 end
	end

	return 0
end

local function upperBound(base, operator)
	local parsed = Version.Parse(base)

	if operator == "^" and parsed[1] > 0 then return (parsed[1] + 1) .. ".0.0" end

	return parsed[1] .. "." .. (parsed[2] + 1) .. ".0"
end

local function matches(version, comparator)
	local operator, base = string.match(comparator, COMPARATOR_PATTERN)
	if not Version.Parse(base) then return false end

	local order = Version.Compare(version, base)

	if operator == "^" or operator == "~" then
		return order >= 0 and Version.Compare(version, upperBound(base, operator)) < 0
	end

	local check = OPERATORS[operator]

	return check ~= nil and check(order)
end

function Version.Satisfies(version, range)
	if not Version.Parse(version) then return false end
	if range == nil or range == "" or range == "*" then return true end

	for comparator in string.gmatch(range, "%S+") do
		if comparator ~= "*" and not matches(version, comparator) then return false end
	end

	return true
end
