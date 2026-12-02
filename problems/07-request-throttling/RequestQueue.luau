--!nonstrict
local RequestQueue = {}
RequestQueue.__index = RequestQueue

function RequestQueue.new(requestsPerMinute, burst)
    local capacity = burst or requestsPerMinute
    return setmetatable({
        _rate = requestsPerMinute / 60,
        _capacity = capacity,
        _tokens = capacity,
        _last = os.clock(),
        _nextTicket = 1,
        _serving = 1,
    }, RequestQueue)
end

function RequestQueue:SetRate(requestsPerMinute, burst)
    self:_refill()
    self._rate = requestsPerMinute / 60
    self._capacity = burst or requestsPerMinute
    self._tokens = math.min(self._tokens, self._capacity)
end

function RequestQueue:_refill()
    local now = os.clock()
    self._tokens = math.min(self._capacity, self._tokens + (now - self._last) * self._rate)
    self._last = now
end

function RequestQueue:_acquire()
    local ticket = self._nextTicket
    self._nextTicket += 1

    while true do
        if ticket == self._serving then
            self:_refill()
            if self._tokens >= 1 then
                self._tokens -= 1
                self._serving += 1
                return
            end
        end
        task.wait(0.1)
    end
end

function RequestQueue:Run(callback, ...)
    self:_acquire()
    return pcall(callback, ...)
end

function RequestQueue:Pending()
    return self._nextTicket - self._serving
end

return RequestQueue
