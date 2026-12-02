local MODULE = DarkRP.Modules:Get("agendas")
local Agendas = DarkRP.Agendas

local Vars = DarkRP.Vars
local Events = DarkRP.Events
local Lang = DarkRP.Lang
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local LINE_BREAK = "//"
local NEWLINE = "\n"
local CONTROL_PATTERN = "%c"
local SPACE_RUN_PATTERN = "%s+"

local function titleOf(agenda)
	return Lang:Has(agenda.title) and Lang:Get(agenda.title) or agenda.title
end

function Agendas:Lines(text)
	local lines = {}

	for _, part in ipairs(string.Explode(LINE_BREAK, Util.CleanUtf8(text or ""), false)) do
		local line = string.Trim((string.gsub(string.gsub(part, CONTROL_PATTERN, " "), SPACE_RUN_PATTERN, " ")))

		if line ~= "" then
			lines[#lines + 1] = line
		end
	end

	return lines
end

function Agendas:Compose(lines)
	return Util.CleanUtf8(string.sub(table.concat(lines, NEWLINE), 1, self.MAX_TEXT))
end

function Agendas:Members(agenda)
	local members = {}

	for _, ply in player.Iterator() do
		if PlayerData:IsLoaded(ply) and self:Of(ply) == agenda then
			members[#members + 1] = ply
		end
	end

	return members
end

function Agendas:Publish(ply)
	local agenda = self:Of(ply)

	Vars:Set(ply, "agenda", agenda and agenda.text or "")
end

function Agendas:SetLines(agenda, lines, actor)
	if #lines > self.MAX_LINES then return false, "agendas.too_many_lines", self.MAX_LINES end

	local text = self:Compose(lines)
	local allowed, reason = Events:Query("CanSetAgenda", actor, agenda, text)

	if allowed == false then return false, reason or "agendas.blocked" end

	text = Events:Reduce("FilterAgendaText", text, actor, agenda)
	agenda.text = isstring(text) and text or ""

	for _, member in ipairs(self:Members(agenda)) do
		self:Publish(member)
		Commands:Reply(member, "info", agenda.text ~= "" and "agendas.updated" or "agendas.cleared", titleOf(agenda))
	end

	Events:Emit("AgendaChanged", agenda, agenda.text, actor)
	Events:Emit("Audit", "agendas", "changed", {actor = actor, target = agenda.id, data = {text = agenda.text}})

	return true
end

function Agendas:SetText(agenda, text, actor)
	return self:SetLines(agenda, self:Lines(text), actor)
end

function Agendas:AddText(agenda, text, actor)
	local lines = string.Explode(NEWLINE, agenda.text, false)
	local combined = agenda.text == "" and {} or lines

	for _, line in ipairs(self:Lines(text)) do
		combined[#combined + 1] = line
	end

	return self:SetLines(agenda, combined, actor)
end

local function manage(method)
	return function(ply, args)
		local agenda = Agendas:Of(ply)

		if not agenda or not Agendas:IsManager(ply, agenda) then
			Commands:Reply(ply, "error", agenda and "agendas.not_manager" or "agendas.none")

			return
		end

		local ok, problem, detail = Agendas[method](Agendas, agenda, args.text or "", ply)

		if not ok then
			Commands:Reply(ply, "error", problem, detail)
		end
	end
end

MODULE:Command("agenda", {
	description = "Write your job's agenda. Use // between lines; leave it empty to clear.",
	playerOnly = true,
	cooldown = 2,
	args = {{name = "text", type = "text", optional = true}},
	run = manage("SetText"),
})

MODULE:Command("addagenda", {
	description = "Add a line to your job's agenda.",
	playerOnly = true,
	cooldown = 2,
	args = {{name = "text", type = "text"}},
	run = manage("AddText"),
})

MODULE:On("PlayerReady", "publish-agenda", function(ply)
	Agendas:Publish(ply)
end)

MODULE:On("PlayerChangedJob", "publish-agenda", function(ply)
	Agendas:Publish(ply)
end)
