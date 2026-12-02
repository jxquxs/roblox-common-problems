--!nonstrict
local DEFAULT_TIMEOUT = 10

local Await = {}

function Await.child(parent, name, timeout)
    timeout = timeout or DEFAULT_TIMEOUT
    local found = parent:WaitForChild(name, timeout)
    if not found then
        warn(string.format("%s.%s was not found after %ds", parent:GetFullName(), name, timeout))
    end
    return found
end

function Await.path(root, names, timeout)
    local current = root
    for _, name in names do
        current = Await.child(current, name, timeout)
        if not current then
            return nil
        end
    end
    return current
end

function Await.character(player, timeout)
    timeout = timeout or DEFAULT_TIMEOUT

    local existing = player.Character
    if existing and existing.Parent then
        return existing
    end

    local signal = Instance.new("BindableEvent")
    local connection = player.CharacterAdded:Connect(function(character)
        signal:Fire(character)
    end)
    local timer = task.delay(timeout, function()
        signal:Fire(nil)
    end)

    local character = signal.Event:Wait()

    connection:Disconnect()
    pcall(task.cancel, timer)
    signal:Destroy()

    if not character then
        warn(string.format("%s has no character after %ds", player.Name, timeout))
    end
    return character
end

function Await.humanoid(player, timeout)
    local character = Await.character(player, timeout)
    if not character then
        return nil
    end
    return Await.child(character, "Humanoid", timeout)
end

return Await
