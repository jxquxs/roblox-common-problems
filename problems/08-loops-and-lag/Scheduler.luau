--!nonstrict
local RunService = game:GetService("RunService")

local Scheduler = {}

local jobs = {}
local connection = nil

local function step()
    local now = os.clock()
    for _, job in table.clone(jobs) do
        if job.active and now >= job.nextRun then
            local elapsed = now - job.lastRun
            job.lastRun = now
            job.nextRun = now + job.interval
            local ok, err = pcall(job.callback, elapsed)
            if not ok then
                warn("scheduled job failed: " .. tostring(err))
            end
        end
    end
end

local function connect()
    if not connection then
        connection = RunService.Heartbeat:Connect(step)
    end
end

local function disconnectIfIdle()
    if #jobs == 0 and connection then
        connection:Disconnect()
        connection = nil
    end
end

function Scheduler.every(interval, callback)
    assert(type(interval) == "number" and interval >= 0, "interval must be a non-negative number")
    assert(type(callback) == "function", "callback must be a function")

    local now = os.clock()
    local job = {
        interval = interval,
        callback = callback,
        nextRun = now + interval,
        lastRun = now,
        active = true,
    }
    table.insert(jobs, job)
    connect()

    return function()
        if not job.active then
            return
        end
        job.active = false
        local index = table.find(jobs, job)
        if index then
            table.remove(jobs, index)
        end
        disconnectIfIdle()
    end
end

function Scheduler.everyFrame(callback)
    return Scheduler.every(0, callback)
end

return Scheduler
