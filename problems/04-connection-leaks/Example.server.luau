local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Maid = require(ServerScriptService:WaitForChild("Maid"))

local Round = {}
Round.__index = Round

function Round.new(duration)
    local self = setmetatable({
        _maid = Maid.new(),
        _remaining = duration,
        _spawned = 0,
    }, Round)

    self._maid:GiveTask(RunService.Heartbeat:Connect(function(dt)
        self:_tick(dt)
    end))

    self._maid:GiveTask(workspace.ChildAdded:Connect(function()
        self._spawned += 1
    end))

    local marker = Instance.new("Part")
    marker.Name = "RoundMarker"
    marker.Anchored = true
    marker.Position = Vector3.new(0, 10, 0)
    marker.Parent = workspace
    self._maid:GiveTask(marker)

    self._maid:GiveTask(function()
        print("round finished, " .. self._spawned .. " instances were added to workspace")
    end)

    return self
end

function Round:_tick(dt)
    self._remaining -= dt
    if self._remaining <= 0 then
        self:Destroy()
    end
end

function Round:Destroy()
    self._maid:Clean()
end

Round.new(30)
