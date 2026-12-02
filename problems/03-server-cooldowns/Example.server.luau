local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Cooldown = require(ServerScriptService:WaitForChild("Cooldown"))

local fireballRemote = ReplicatedStorage:WaitForChild("CastFireball")

local DAMAGE = 25
local RANGE = 200
local fireballCooldown = Cooldown.new(3)

fireballRemote.OnServerEvent:Connect(function(player, targetPosition)
    if typeof(targetPosition) ~= "Vector3" then
        return
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end

    local offset = targetPosition - root.Position
    local distance = offset.Magnitude
    if distance ~= distance or distance < 0.001 or distance == math.huge then
        return
    end

    if not fireballCooldown:TryUse(player) then
        return
    end

    local params = RaycastParams.new()
    params.FilterDescendantsInstances = { character }

    local result = workspace:Raycast(root.Position, offset.Unit * RANGE, params)
    local hit = result and result.Instance
    local humanoid = hit and hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid:TakeDamage(DAMAGE)
    end
end)
