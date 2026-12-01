local Controller = DarkRP.Controller or {}

DarkRP.Controller = Controller

local Profiler = DarkRP.Profiler
local IsValid = IsValid
local CurTime = CurTime
local SysTime = SysTime
local isentity = isentity
local DEFAULT_BUDGET = 0.002
local MIN_INTERVAL = 0.05
local JITTER_FLOOR = 0.5

Controller.heap = Controller.heap or {}
Controller.tasks = Controller.tasks or {}
Controller.budget = Controller.budget or DEFAULT_BUDGET
Controller.deferred = Controller.deferred or 0
Controller.executed = Controller.executed or 0

local function reportTaskError(err)
	ErrorNoHaltWithStack(err)
end

local function siftUp(heap, index)
	local task = heap[index]

	while index > 1 do
		local parentIndex = math.floor(index / 2)
		local parent = heap[parentIndex]
		if parent.due <= task.due then break end

		heap[index] = parent
		index = parentIndex
	end

	heap[index] = task
end

local function siftDown(heap, index)
	local size = #heap
	local task = heap[index]

	while true do
		local childIndex = index * 2
		if childIndex > size then break end

		if childIndex < size and heap[childIndex + 1].due < heap[childIndex].due then
			childIndex = childIndex + 1
		end

		if heap[childIndex].due >= task.due then break end

		heap[index] = heap[childIndex]
		index = childIndex
	end

	heap[index] = task
end

local function push(heap, task)
	heap[#heap + 1] = task
	siftUp(heap, #heap)
end

local function pop(heap)
	local size = #heap
	local top = heap[1]

	heap[1] = heap[size]
	heap[size] = nil

	if size > 1 then
		siftDown(heap, 1)
	end

	return top
end

function Controller:Register(key, interval, callback)
	local existing = self.tasks[key]

	if existing then
		existing.cancelled = true
	end

	local label = isentity(key) and key:GetClass() or tostring(key)
	local now = CurTime()
	local period = math.max(interval, MIN_INTERVAL)

	local task = {
		key = key,
		interval = period,
		callback = Profiler:Wrap("controller", label, callback or key.ControllerTick),
		due = now + period * (JITTER_FLOOR + math.random() * (1 - JITTER_FLOOR)),
		last = now,
	}

	self.tasks[key] = task
	push(self.heap, task)

	return task
end

function Controller:Unregister(key)
	local task = self.tasks[key]
	if not task then return end

	task.cancelled = true
	self.tasks[key] = nil
end

function Controller:SetInterval(key, interval)
	local task = self.tasks[key]
	if not task then return end

	task.interval = math.max(interval, MIN_INTERVAL)
end

function Controller:IsRegistered(key)
	return self.tasks[key] ~= nil
end

function Controller:Count()
	return table.Count(self.tasks)
end

local function isStale(task)
	if task.cancelled then return true end

	return isentity(task.key) and not IsValid(task.key)
end

function Controller:Execute(task, now)
	if isStale(task) then
		if self.tasks[task.key] == task then
			self.tasks[task.key] = nil
		end

		return
	end

	xpcall(task.callback, reportTaskError, task.key, now, now - task.last)
	self.executed = self.executed + 1
	task.last = now
	task.due = now + task.interval

	if not task.cancelled then
		push(self.heap, task)
	end
end

function Controller:Run(now)
	local heap = self.heap
	local deadline = SysTime() + self.budget

	while heap[1] and heap[1].due <= now do
		self:Execute(pop(heap), now)

		if SysTime() > deadline then
			self.deferred = self.deferred + 1

			return
		end
	end
end

hook.Add("Think", "darkrp/core/controller-run", function()
	local first = Controller.heap[1]
	if not first or first.due > CurTime() then return end

	Controller:Run(CurTime())
end)
