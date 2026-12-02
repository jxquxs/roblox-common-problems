--!nonstrict
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local STORE_NAME = "PlayerData_v1"
local LOCK_TIMEOUT = 1800
local LOAD_ATTEMPTS = 6
local LOCKED_RETRY_DELAY = 5
local MAX_RETRIES = 5
local AUTOSAVE_INTERVAL = 120

local TEMPLATE = {
    Coins = 0,
    Level = 1,
    Inventory = {},
}

local SERVER_ID = game.JobId ~= "" and game.JobId or "studio"
local store = DataStoreService:GetDataStore(STORE_NAME)
local sessions = {}
local leaving = {}

local SessionData = {}

local function deepCopy(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for key, inner in value do
        copy[key] = deepCopy(inner)
    end
    return copy
end

local function reconcile(data, template)
    for key, default in template do
        if data[key] == nil then
            data[key] = deepCopy(default)
        elseif type(default) == "table" and type(data[key]) == "table" then
            reconcile(data[key], default)
        end
    end
end

local function withRetries(callback)
    local lastError
    for attempt = 1, MAX_RETRIES do
        local ok, result = pcall(callback)
        if ok then
            return true, result
        end
        lastError = result
        warn(string.format("data store call failed (%d/%d): %s", attempt, MAX_RETRIES, tostring(result)))
        if attempt < MAX_RETRIES then
            task.wait(2 ^ (attempt - 1))
        end
    end
    return false, lastError
end

local function claim(key)
    local claimed = false
    local ok, record = withRetries(function()
        return store:UpdateAsync(key, function(old)
            local now = os.time()
            if old and old.LockId and old.LockId ~= SERVER_ID and now - old.LockTime < LOCK_TIMEOUT then
                claimed = false
                return nil
            end
            claimed = true
            old = old or { Data = {} }
            old.LockId = SERVER_ID
            old.LockTime = now
            return old
        end)
    end)
    if not ok then
        return "error", record
    end
    if not claimed then
        return "locked"
    end
    return "ok", record
end

local function write(session, release)
    local lost = false
    local ok = withRetries(function()
        return store:UpdateAsync(session.Key, function(old)
            if old and old.LockId ~= SERVER_ID then
                lost = true
                return nil
            end
            lost = false
            return {
                Data = session.Data,
                LockId = if release then nil else SERVER_ID,
                LockTime = os.time(),
            }
        end)
    end)
    if lost then
        warn("lost the session lock for " .. session.Key .. ", nothing was written")
        return false
    end
    return ok
end

local function load(player)
    while leaving[player.UserId] do
        task.wait(0.2)
    end

    local key = "Player_" .. player.UserId
    for _ = 1, LOAD_ATTEMPTS do
        if player.Parent ~= Players then
            return
        end

        local status, record = claim(key)
        if status == "ok" then
            if player.Parent ~= Players then
                write({ Key = key, Data = record.Data }, true)
                return
            end
            reconcile(record.Data, TEMPLATE)
            sessions[player] = { Key = key, Data = record.Data, Saving = false, Releasing = false }
            return
        elseif status == "locked" then
            task.wait(LOCKED_RETRY_DELAY)
        else
            break
        end
    end

    if player.Parent == Players then
        player:Kick("Your data could not be loaded. Rejoin in a minute. Nothing was lost.")
    end
end

function SessionData.Get(player)
    local session = sessions[player]
    return session and session.Data
end

function SessionData.WaitFor(player)
    while player.Parent == Players and not sessions[player] do
        task.wait(0.1)
    end
    return SessionData.Get(player)
end

function SessionData.Save(player, release)
    local session = sessions[player]
    if not session then
        return false
    end
    while session.Saving do
        task.wait()
    end
    session.Saving = true
    local ok = write(session, release == true)
    session.Saving = false
    return ok
end

local function releasePlayer(player)
    local session = sessions[player]
    if not session then
        return
    end
    if session.Releasing then
        while sessions[player] do
            task.wait()
        end
        return
    end
    session.Releasing = true
    leaving[player.UserId] = true
    SessionData.Save(player, true)
    sessions[player] = nil
    leaving[player.UserId] = nil
end

Players.PlayerAdded:Connect(load)
for _, player in Players:GetPlayers() do
    task.spawn(load, player)
end

Players.PlayerRemoving:Connect(releasePlayer)

task.spawn(function()
    while true do
        task.wait(AUTOSAVE_INTERVAL)
        for player, session in sessions do
            if not session.Releasing then
                task.spawn(SessionData.Save, player, false)
            end
        end
    end
end)

game:BindToClose(function()
    local pending = 0
    for player in sessions do
        pending += 1
        task.spawn(function()
            releasePlayer(player)
            pending -= 1
        end)
    end
    while pending > 0 do
        task.wait()
    end
end)

return SessionData
