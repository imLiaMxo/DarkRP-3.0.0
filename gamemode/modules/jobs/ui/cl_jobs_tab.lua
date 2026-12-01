local Jobs = DarkRP.Jobs

local L = DarkRP.L
local Currency = DarkRP.Currency
local TAB_ORDER = 10
local ROW_HEIGHT = 84
local STRIPE_WIDTH = 5
local BUTTON_WIDTH = 150
local MODEL_BUTTON_WIDTH = 150
local TEXT_LINE = 24

local function slotsText(job)
	local limit = Jobs:Limit(job)
	local count = Jobs:Count(job.id)

	if limit == 0 then return L("jobs.unlimited", count) end

	return L("jobs.slots", count, limit)
end

local function paintJob(UI, job)
	return function(_, width, height)
		local colors = UI.colors
		local padding = UI:Metric("padding")
		local line = UI:Scale(TEXT_LINE)
		local left = UI:Scale(STRIPE_WIDTH) + padding

		UI:Box(0, 0, width, height, colors.surface)
		UI:Box(0, 0, UI:Scale(STRIPE_WIDTH), height, job.color, 0)
		UI:Text(job.name, "BodyBold", left, padding)
		UI:Text(slotsText(job) .. "   " .. L("jobs.salary", Currency:FormatMajor(job.salary)), "Small", left, padding + line, colors.money)
		UI:Text(job.description, "Small", left, padding + line * 2, colors.muted)
	end
end

local function addActions(UI, row, job)
	local become = UI:Button(row, L(job.vote and "jobs.vote" or "jobs.become"), function()
		Jobs:RequestJob(job.id)
	end, "primary")

	become:Dock(RIGHT)
	become:SetWide(UI:Scale(BUTTON_WIDTH))
	become.Think = function(control)
		local current = LocalPlayer():Team() == job.team

		control:SetEnabled(not current)
		control:SetLabel(L(current and "jobs.current" or (job.vote and "jobs.vote" or "jobs.become")))
	end

	if #job.models < 2 then return end

	local model = UI:Button(row, L("jobs.next_model"), function()
		Jobs:NextModel(job.id)
	end)

	model:Dock(RIGHT)
	model:SetWide(UI:Scale(MODEL_BUTTON_WIDTH))
	model:DockMargin(0, 0, UI:Metric("gap"), 0)
end

local function addJob(UI, parent, job)
	local padding = UI:Metric("padding")
	local row = UI:Row(parent, UI:Scale(ROW_HEIGHT), false)

	row:DockPadding(padding, padding, padding, padding)
	row.Paint = paintJob(UI, job)
	addActions(UI, row, job)
end

local function addHeading(UI, parent, category)
	local heading = UI:Label(parent, Jobs:CategoryName(category), "Heading", category.color)

	heading:Dock(TOP)
	heading:DockMargin(0, UI:Metric("gap"), 0, UI:Metric("gap"))
end

local function build(UI, parent)
	local scroll = UI:Scroll(parent)
	local previousCategory

	scroll:Dock(FILL)

	for _, job in ipairs(Jobs:GetAll()) do
		if job.category ~= previousCategory then
			addHeading(UI, scroll, Jobs:GetCategory(job.category))
			previousCategory = job.category
		end

		addJob(UI, scroll, job)
	end
end

local interface = DarkRP.Services:Get("UI")

if interface then
	interface.Menu:RegisterTab("jobs", {
		title = "jobs.tab",
		icon = "briefcase",
		order = TAB_ORDER,
		build = function(parent) build(interface, parent) end,
	})
end
