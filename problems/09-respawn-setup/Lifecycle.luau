--!nonstrict
local Players = game:GetService("Players")

local CHARACTER_TIMEOUT = 10

local Lifecycle = {}

local function runCleanups(cleanups)
    for index = #cleanups, 1, -1 do
        local item = cleanups[index]
        cleanups[index] = nil
        local ok, err = pcall(function()
            if typeof(item) == "RBXScriptConnection" then
                item:Disconnect()
            elseif type(item) == "function" then
                item()
            elseif typeof(item) == "Instance" then
                item:Destroy()
            end
        end)
        if not ok then
            warn("cleanup failed: " .. tostring(err))
        end
    end
end

local function newTracker()
    local cleanups = {}
    local function track(item)
        table.insert(cleanups, item)
        return item
    end
    return cleanups, track
end

function Lifecycle.onPlayer(setup)
    local active = {}

    local function start(player)
        local cleanups, track = newTracker()
        active[player] = cleanups
        local ok, err = pcall(setup, player, track)
        if not ok then
            warn("player setup failed: " .. tostring(err))
        end
    end

    Players.PlayerAdded:Connect(start)
    Players.PlayerRemoving:Connect(function(player)
        local cleanups = active[player]
        if cleanups then
            active[player] = nil
            runCleanups(cleanups)
        end
    end)

    for _, player in Players:GetPlayers() do
        task.spawn(start, player)
    end
end

function Lifecycle.onCharacter(setup)
    local function handle(player, character)
        local humanoid = character:WaitForChild("Humanoid", CHARACTER_TIMEOUT)
        local root = character:WaitForChild("HumanoidRootPart", CHARACTER_TIMEOUT)
        if not humanoid or not root or not character.Parent then
            return
        end

        local cleanups, track = newTracker()
        character.Destroying:Once(function()
            runCleanups(cleanups)
        end)

        local ok, err = pcall(setup, player, character, humanoid, root, track)
        if not ok then
            warn("character setup failed: " .. tostring(err))
        end
    end

    local function watch(player)
        player.CharacterAdded:Connect(function(character)
            task.spawn(handle, player, character)
        end)
        if player.Character then
            task.spawn(handle, player, player.Character)
        end
    end

    Players.PlayerAdded:Connect(watch)
    for _, player in Players:GetPlayers() do
        task.spawn(watch, player)
    end
end

return Lifecycle
