local ntfy = require("/lib/ntfy")
local blacklist = require("/etc/blacklist") or {}

local detector = peripheral.find("playerDetector")

local side = "back"
local range = 500
local log_path = "/var/log/detector.log"

local handler, r = io.open(log_path, "a")
if not handler then
    print(r)
    return
end

local ntfy_api, r = ntfy.new({
    url_path = "/etc/ntfy-url.env",
    topic_path = "/etc/ntfy-topic.env"
})
if not ntfy_api then error(r) end

local last_present = {}

local function time()
    return os.date("!%Y-%m-%d %H:%M:%S", math.floor(os.epoch("UTC") / 1000))
end

while true do
    local on = true
    local present = {}

    for _, name in ipairs(detector.getPlayersInRange(range)) do
        if blacklist[name] then
            on = false
            present[name] = true
        end
    end

    redstone.setOutput(side, on)

    for name in pairs(present) do
        if not last_present[name] then
            local pos = detector.getPlayerPos(name)
            local msg = string.format("[%s] %s in %dm range: (x=%d, y=%d, z=%d)\n", time(), name, range, pos.x, pos.y, pos.z)

            ntfy_api:notify(msg, "Player Detector")
            handler:write(msg)
            handler:flush()
        end
    end

    for name in pairs(last_present) do
        if not present[name] then
            local msg = string.format("[%s] %s no longer in %dm range\n", time(), name, range)

            handler:write(msg)
            handler:flush()
        end
    end

    last_present = present
    sleep(1)
end
