local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local Net = DarkRP.Net
local Util = DarkRP.Util
local Database = DarkRP.Database
local PAGE_SIZE = Admin.AUDIT_PAGE
local PREVIEW_LENGTH = Admin.PREVIEW_LENGTH

local function optional(text)
	local trimmed = string.Trim(text)

	return trimmed ~= "" and trimmed or nil
end

local function resolveActor(text)
	local query = optional(text)
	if not query then return nil end

	local found = Util.FindPlayer(query)

	return found and found:SteamID64() or query
end

local function preview(data)
	if not istable(data) or next(data) == nil then return "" end

	return string.sub(util.TableToJSON(data), 1, PREVIEW_LENGTH)
end

function Admin:AuditPage(filter, page, callback)
	local query = {
		category = filter.category,
		actor = filter.actor,
		target = filter.target,
		limit = PAGE_SIZE + 1,
		offset = page * PAGE_SIZE,
	}

	Database:Flush(function()
		DarkRP.Audit:Query(query, function(rows)
			local lines = {}

			for index = 1, math.min(#rows, PAGE_SIZE) do
				local row = rows[index]

				lines[index] = {
					time = row.created_at,
					category = row.category,
					action = row.action,
					actor = row.actor or "",
					target = row.target or "",
					data = preview(row.data),
				}
			end

			callback(lines, #rows > PAGE_SIZE)
		end)
	end)
end

MODULE:Receive("admin/audit-request", function(ply, category, actor, target, page)
	local filter = {category = optional(category), actor = resolveActor(actor), target = optional(target)}

	Admin:AuditPage(filter, page, function(lines, hasMore)
		if not IsValid(ply) then return end

		for _, line in ipairs(lines) do
			line.actor = Admin:ActorName(line.actor ~= "" and line.actor or nil)
		end

		Net:Send("admin/audit-page", ply, page, hasMore, lines)
	end)
end)
