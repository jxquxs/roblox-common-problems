local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Scheduler = require(ReplicatedStorage:WaitForChild("Scheduler"))

local TAG = "Spinner"
local SPIN_SPEED = 2

local spinners = {}

local function add(instance)
    if instance:IsA("BasePart") then
        spinners[instance] = true
    end
end

CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(instance)
    spinners[instance] = nil
end)
for _, instance in CollectionService:GetTagged(TAG) do
    add(instance)
end

Scheduler.everyFrame(function(dt)
    for part in spinners do
        part.CFrame *= CFrame.Angles(0, dt * SPIN_SPEED, 0)
    end
end)
