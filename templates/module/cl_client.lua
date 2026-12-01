local MODULE = DarkRP.Modules:Get("example")
local Example = MODULE:Service("Example")

local Net = DarkRP.Net
local Events = DarkRP.Events

Example.total = Example.total or 0

function Example:GetTotal()
	return self.total
end

function Example:RequestCollect(crate)
	return Net:SendToServer("example/collect", crate)
end

MODULE:Receive("example/total", function(total)
	Example.total = total
	Events:Emit("ExampleTotalChanged", total)
end)
