local MODULE = DarkRP.Modules:Get("police")
local Police = DarkRP.Police

local Database = DarkRP.Database
local TABLE_NAME = "darkrp_jail_positions"

Police.jailPositions = Police.jailPositions or {}

MODULE:Table(TABLE_NAME, {
	columns = {
		{"id", "bigint"},
		{"map", "string", length = 64},
		{"pos_x", "number"},
		{"pos_y", "number"},
		{"pos_z", "number"},
	},
	primary = {"id"},
	indexes = {{"map"}},
})

function Police:AddJailPosition(position)
	self.jailPositions[#self.jailPositions + 1] = Vector(position)

	Database:QueueInsert(TABLE_NAME, {
		id = Database:NextId(),
		map = game.GetMap(),
		pos_x = position.x,
		pos_y = position.y,
		pos_z = position.z,
	})

	return #self.jailPositions
end

function Police:ClearJailPositions()
	self.jailPositions = {}
	Database:QueueDelete(TABLE_NAME, {map = game.GetMap()})
end

function Police:GetJailPosition()
	local count = #self.jailPositions
	if count == 0 then return nil end

	return self.jailPositions[math.random(count)]
end

function Police:LoadJailPositions()
	Database:Select(TABLE_NAME, {where = {map = game.GetMap()}}, function(rows)
		local positions = {}

		for i, row in ipairs(rows) do
			positions[i] = Vector(row.pos_x, row.pos_y, row.pos_z)
		end

		self.jailPositions = positions
	end)
end

MODULE:On("DatabaseReady", "load-jail-positions", function()
	Police:LoadJailPositions()
end)

if Database:IsReady() then
	Police:LoadJailPositions()
end
