local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local Models = Inventory.Models or {cache = {}, order = {}}

Inventory.Models = Models

local CACHE_LIMIT = 128
local FIELD_OF_VIEW = 28
local NEAR_PLANE = 1
local FAR_SCALE = 4
local PITCH = 18
local CAMERA_YAW = 180
local FIT = 1.08
local HALF = 0.5
local AMBIENT = 0.32
local TOP_LIGHT = 1.15
local FRONT_LIGHT = 0.8
local BACK_LIGHT = 0.35
local FULL = 1
local BOX_FRONT = 0
local BOX_BACK = 1
local BOX_TOP = 4
local MODEL_FOLDER = "models/"
local MODEL_EXTENSION = "mdl"
local SEARCH_PATH = "GAME"

local centre = Vector()
local camera = Vector()
local lookAngle = Angle(PITCH, CAMERA_YAW, 0)
local modelAngle = Angle()
local pitchCos = math.cos(math.rad(PITCH))
local pitchSin = math.sin(math.rad(PITCH))
local viewScale = FIT / math.sin(math.rad(FIELD_OF_VIEW * HALF))

local function isAvailable(model)
	if not isstring(model) or string.sub(model, 1, #MODEL_FOLDER) ~= MODEL_FOLDER then return false end

	return string.GetExtensionFromFilename(model) == MODEL_EXTENSION and file.Exists(model, SEARCH_PATH)
end

local function evict()
	local model = table.remove(Models.order, 1)
	if not model then return end

	local entry = Models.cache[model]

	if entry and IsValid(entry.entity) then
		entry.entity:Remove()
	end

	Models.cache[model] = nil
end

local function create(model)
	if not isAvailable(string.lower(model)) then return false end

	local entity = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(entity) then return false end

	local mins, maxs = entity:GetRenderBounds()
	local radius = mins:Distance(maxs) * HALF

	if radius <= 0 then
		entity:Remove()

		return false
	end

	entity:SetNoDraw(true)
	entity:SetIK(false)

	return {
		entity = entity,
		centerX = (mins.x + maxs.x) * HALF,
		centerY = (mins.y + maxs.y) * HALF,
		centerZ = (mins.z + maxs.z) * HALF,
		distance = radius * viewScale,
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
	return isstring(model) and model ~= "" and self:Get(model) ~= false
end

function Models:Draw(model, x, y, width, height, yaw, alpha)
	local entry = self:Get(model)
	if not entry then return false end

	local entity = entry.entity
	local distance = entry.distance

	modelAngle:SetUnpacked(0, yaw, 0)
	centre:SetUnpacked(entry.centerX, entry.centerY, entry.centerZ)
	centre:Rotate(modelAngle)
	centre:Mul(-1)
	camera:SetUnpacked(distance * pitchCos, 0, distance * pitchSin)
	entity:SetAngles(modelAngle)
	entity:SetPos(centre)
	entity:SetupBones()

	cam.Start3D(camera, lookAngle, FIELD_OF_VIEW, x, y, width, height, NEAR_PLANE, distance * FAR_SCALE)
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(vector_origin)
	render.ResetModelLighting(AMBIENT, AMBIENT, AMBIENT)
	render.SetModelLighting(BOX_TOP, TOP_LIGHT, TOP_LIGHT, TOP_LIGHT)
	render.SetModelLighting(BOX_FRONT, FRONT_LIGHT, FRONT_LIGHT, FRONT_LIGHT)
	render.SetModelLighting(BOX_BACK, BACK_LIGHT, BACK_LIGHT, BACK_LIGHT)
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

Models:Clear()

MODULE:Hook("ShutDown", "remove-item-models", function()
	Models:Clear()
end)

MODULE:OnUnload(function()
	Models:Clear()
end)
