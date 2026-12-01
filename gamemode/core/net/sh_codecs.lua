local Net = DarkRP.Net or {}

DarkRP.Net = Net

Net.INVALID = Net.INVALID or {}
Net.internIds = Net.internIds or {}
Net.internNames = Net.internNames or {}

local INVALID = Net.INVALID
local Util = DarkRP.Util
local IsFinite = Util.IsFinite
local MAX_BITS = 32
local HASH_BITS = 32
local ENTITY_INDEX_BITS = 13
local PLAYER_INDEX_BITS = 8
local MAX_SAFE_INTEGER = 2 ^ 53
local LOG_TWO = math.log(2)
local MAP_MAX_ENTRIES = 32
local MAP_KEY_LENGTH = 48
local MAP_STRING_LENGTH = 512
local MAP_TYPE_BITS = 2
local MAP_BOOLEAN = 0
local MAP_NUMBER = 1
local MAP_STRING = 2
local JSON_MAX_LENGTH = 60000

local uintCodecs = {}
local intCodecs = {}
local stringCodecs = {}

local function bitsFor(maximum)
	return math.max(1, math.ceil(math.log(maximum + 1) / LOG_TWO))
end

Net.BitsFor = bitsFor

function Net:Intern(name)
	local existing = self.internIds[name]
	if existing then return existing end

	local id = tonumber(util.CRC(name))
	local collision = self.internNames[id]

	if collision then
		error(string.format("interned name '%s' collides with '%s'", name, collision), 2)
	end

	self.internIds[name] = id
	self.internNames[id] = name

	return id
end

function Net.Custom(write, read)
	return {Write = write, Read = read}
end

function Net.UInt(bits)
	if bits > MAX_BITS then error("unsigned integers are limited to 32 bits", 2) end

	local codec = uintCodecs[bits]
	if codec then return codec end

	codec = {
		Write = function(value) net.WriteUInt(value, bits) end,
		Read = function() return net.ReadUInt(bits) end,
	}
	uintCodecs[bits] = codec

	return codec
end

function Net.Int(bits)
	if bits > MAX_BITS then error("integers are limited to 32 bits", 2) end

	local codec = intCodecs[bits]
	if codec then return codec end

	codec = {
		Write = function(value) net.WriteInt(value, bits) end,
		Read = function() return net.ReadInt(bits) end,
	}
	intCodecs[bits] = codec

	return codec
end

function Net.String(maxLength)
	local codec = stringCodecs[maxLength]
	if codec then return codec end

	codec = {
		Write = function(value) net.WriteString(string.sub(value, 1, maxLength)) end,
		Read = function()
			local value = net.ReadString()
			if #value > maxLength then return INVALID end

			return SERVER and Util.CleanUtf8(value) or value
		end,
	}
	stringCodecs[maxLength] = codec

	return codec
end

Net.Bool = {
	Write = function(value) net.WriteBool(value == true) end,
	Read = function() return net.ReadBool() end,
}

Net.Float = {
	Write = function(value) net.WriteFloat(value) end,
	Read = function()
		local value = net.ReadFloat()
		if not IsFinite(value) then return INVALID end

		return value
	end,
}

Net.Double = {
	Write = function(value) net.WriteDouble(value) end,
	Read = function()
		local value = net.ReadDouble()
		if not IsFinite(value) then return INVALID end

		return value
	end,
}

Net.Money = {
	Write = function(value) net.WriteDouble(value) end,
	Read = function()
		local value = net.ReadDouble()
		local valid = IsFinite(value) and value % 1 == 0 and math.abs(value) < MAX_SAFE_INTEGER
		if not valid then return INVALID end

		return value
	end,
}

Net.Vector = {
	Write = function(value) net.WriteVector(value) end,
	Read = function() return net.ReadVector() end,
}

Net.Angle = {
	Write = function(value) net.WriteAngle(value) end,
	Read = function() return net.ReadAngle() end,
}

Net.Color = {
	Write = function(value) net.WriteColor(value, true) end,
	Read = function() return net.ReadColor(true) end,
}

Net.Entity = {
	Write = function(value) net.WriteEntity(value) end,
	Read = function()
		local entity = net.ReadEntity()
		if not IsValid(entity) then return INVALID end

		return entity
	end,
}

Net.Player = {
	Write = function(value) net.WriteEntity(value) end,
	Read = function()
		local entity = net.ReadEntity()
		if not IsValid(entity) or not entity:IsPlayer() then return INVALID end

		return entity
	end,
}

Net.EntityIndex = Net.UInt(ENTITY_INDEX_BITS)
Net.PlayerIndex = Net.UInt(PLAYER_INDEX_BITS)

Net.Id = {
	Write = function(name)
		local id = Net.internIds[name]
		if not id then error(string.format("'%s' has not been interned", tostring(name)), 3) end

		net.WriteUInt(id, HASH_BITS)
	end,
	Read = function()
		return Net.internNames[net.ReadUInt(HASH_BITS)] or INVALID
	end,
}

Net.LooseId = {
	Write = function(name) net.WriteUInt(Net.internIds[name] or 0, HASH_BITS) end,
	Read = function()
		return Net.internNames[net.ReadUInt(HASH_BITS)] or false
	end,
}

Net.Json = {
	Write = function(value) net.WriteString(util.TableToJSON(value)) end,
	Read = function()
		local text = net.ReadString()
		if #text > JSON_MAX_LENGTH then return INVALID end

		return util.JSONToTable(text) or INVALID
	end,
}

function Net.Enum(options)
	local bits = bitsFor(#options)
	local indices = {}

	for index, option in ipairs(options) do
		indices[option] = index
	end

	return {
		Write = function(value) net.WriteUInt(indices[value] or 0, bits) end,
		Read = function() return options[net.ReadUInt(bits)] or INVALID end,
	}
end

function Net.Optional(codec)
	return {
		Write = function(value)
			local present = value ~= nil

			net.WriteBool(present)
			if present then codec.Write(value) end
		end,
		Read = function()
			if not net.ReadBool() then return nil end

			return codec.Read()
		end,
	}
end

function Net.Array(codec, maxCount)
	local countBits = bitsFor(maxCount)

	return {
		Write = function(list)
			local count = math.min(#list, maxCount)

			net.WriteUInt(count, countBits)

			for i = 1, count do
				codec.Write(list[i])
			end
		end,
		Read = function()
			local count = net.ReadUInt(countBits)
			if count > maxCount then return INVALID end

			local list = {}

			for i = 1, count do
				local value = codec.Read()
				if value == INVALID then return INVALID end

				list[i] = value
			end

			return list
		end,
	}
end

function Net.Struct(fields)
	local count = #fields

	return {
		Write = function(record)
			for i = 1, count do
				fields[i][2].Write(record[fields[i][1]])
			end
		end,
		Read = function()
			local record = {}

			for i = 1, count do
				local value = fields[i][2].Read()
				if value == INVALID then return INVALID end

				record[fields[i][1]] = value
			end

			return record
		end,
	}
end

local function writeMapValue(value)
	if isbool(value) then
		net.WriteUInt(MAP_BOOLEAN, MAP_TYPE_BITS)
		net.WriteBool(value)

		return
	end

	if isnumber(value) then
		net.WriteUInt(MAP_NUMBER, MAP_TYPE_BITS)
		net.WriteDouble(value)

		return
	end

	net.WriteUInt(MAP_STRING, MAP_TYPE_BITS)
	net.WriteString(string.sub(tostring(value), 1, MAP_STRING_LENGTH))
end

local function readMapValue()
	local kind = net.ReadUInt(MAP_TYPE_BITS)

	if kind == MAP_BOOLEAN then return net.ReadBool() end

	if kind == MAP_NUMBER then
		local number = net.ReadDouble()

		return IsFinite(number) and number or INVALID
	end

	if kind ~= MAP_STRING then return INVALID end

	local text = net.ReadString()

	return #text <= MAP_STRING_LENGTH and text or INVALID
end

local function isMapPrimitive(key, value)
	return isstring(key) and #key <= MAP_KEY_LENGTH and (isbool(value) or isnumber(value) or isstring(value))
end

Net.Map = {
	Write = function(map)
		local keys = {}

		for key, value in pairs(map or {}) do
			if isMapPrimitive(key, value) and #keys < MAP_MAX_ENTRIES then
				keys[#keys + 1] = key
			end
		end

		net.WriteUInt(#keys, bitsFor(MAP_MAX_ENTRIES))

		for i = 1, #keys do
			net.WriteString(keys[i])
			writeMapValue(map[keys[i]])
		end
	end,
	Read = function()
		local count = net.ReadUInt(bitsFor(MAP_MAX_ENTRIES))
		if count > MAP_MAX_ENTRIES then return INVALID end

		local map = {}

		for _ = 1, count do
			local key = net.ReadString()
			local value = readMapValue()
			if #key > MAP_KEY_LENGTH or value == INVALID then return INVALID end

			map[key] = value
		end

		return map
	end,
}
