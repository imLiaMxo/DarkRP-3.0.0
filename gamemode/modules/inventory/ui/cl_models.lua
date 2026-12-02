local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local Models = Inventory.Models or {cache = {}, order = {}}

Inventory.Models = Models

local CACHE_LIMIT = 128
local FIELD_OF_VIEW = 30
local NEAR_PLANE = 2
local FAR_PLANE = 4096
local PITCH = 14
local CAMERA_YAW = 180
local FIT = 1.08
local MIN_RADIUS = 1
local HALF = 0.5
local AMBIENT = 0.7
local KEY_LIGHT = 1.25
local FILL_LIGHT = 0.9
local FULL = 1
local BOX_FRONT = 0
local BOX_TOP = 4

local focus = Vector()
local camera = Vector()
local lookAngle = Angle(PITCH, CAMERA_YAW, 0)
local modelAngle = Angle()
local pitchCos = math.cos(math.rad(PITCH))
local pitchSin = math.sin(math.rad(PITCH))
local viewScale = FIT / math.tan(math.rad(FIELD_OF_VIEW) * HALF)

local function evict()
	local model = table.remove(Models.order, 1)
	local entry = model and Models.cache[model]

	if entry and IsValid(entry.entity) then
		entry.entity:Remove()
	end

	Models.cache[model] = nil
end

local function create(model)
	if not isstring(model) or model == "" or not util.IsValidModel(model) then return false end

	local entity = ClientsideModel(model, RENDERGROUP_OTHER)
	if not IsValid(entity) then return false end

	local mins, maxs = entity:GetRenderBounds()

	entity:SetNoDraw(true)

	return {
		entity = entity,
		centerX = (mins.x + maxs.x) * HALF,
		centerY = (mins.y + maxs.y) * HALF,
		centerZ = (mins.z + maxs.z) * HALF,
		radius = math.max(mins:Distance(maxs) * HALF, MIN_RADIUS),
	}
end

function Models:Get(model)
	local entry = self.cache[model]

	if entry and not IsValid(entry.entity) then
		entry = nil
	end

	if entry ~= nil then return entry end

	entry = create(model)
	self.cache[model] = entry

	if entry then
		self.order[#self.order + 1] = model
	end

	if #self.order > CACHE_LIMIT then
		evict()
	end

	return entry
end

function Models:CanDraw(model)
	return self:Get(model) ~= false
end

function Models:Draw(model, x, y, width, height, yaw, alpha)
	local entry = self:Get(model)
	if not entry then return false end

	local entity = entry.entity
	local radians = math.rad(yaw)
	local cos, sin = math.cos(radians), math.sin(radians)
	local distance = entry.radius * viewScale

	focus:SetUnpacked(entry.centerX * cos - entry.centerY * sin, entry.centerX * sin + entry.centerY * cos, entry.centerZ)
	camera:SetUnpacked(focus.x + distance * pitchCos, focus.y, focus.z + distance * pitchSin)
	modelAngle:SetUnpacked(0, yaw, 0)
	entity:SetPos(vector_origin)
	entity:SetAngles(modelAngle)

	cam.Start3D(camera, lookAngle, FIELD_OF_VIEW, x, y, width, height, NEAR_PLANE, FAR_PLANE)
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(focus)
	render.ResetModelLighting(AMBIENT, AMBIENT, AMBIENT)
	render.SetModelLighting(BOX_FRONT, FILL_LIGHT, FILL_LIGHT, FILL_LIGHT)
	render.SetModelLighting(BOX_TOP, KEY_LIGHT, KEY_LIGHT, KEY_LIGHT)
	render.SetColorModulation(FULL, FULL, FULL)
	render.SetBlend(alpha)
	entity:DrawModel()
	render.SetBlend(FULL)
	render.SuppressEngineLighting(false)
	cam.End3D()

	return true
end

function Models:Clear()
	for _, entry in pairs(self.cache) do
		if entry and IsValid(entry.entity) then
			entry.entity:Remove()
		end
	end

	self.cache = {}
	self.order = {}
end

MODULE:OnUnload(function()
	Models:Clear()
end)
