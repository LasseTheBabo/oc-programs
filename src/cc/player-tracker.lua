local ntfy = require("/lib/ntfy")
local bases = require("/etc/bases")

local detector = peripheral.find("playerDetector")

local time = 0.5
local worldRadius = 5000 -- square, not circle
local ntfyName = "Player Tracker"
local last = {}
local outOfBase = {}
local outOfRange = {}
local lastTime = os.epoch("utc") / 1000

local ntfy_api, r = ntfy.new({
    url_path = "/etc/ntfy-url.env",
    topic_path = "/etc/ntfy-topic.env"
})
if not ntfy_api then error(r) end

local function isOutOfBase(name, x, z)
    local list = bases[name]
    if not list then return nil end

    for _, c in ipairs(list) do
        local dx, dz = x - c.x, z - c.z
        if c.r * c.r > dx * dx + dz * dz then return false end
    end

    return true
end

local function num(n)
    return type(n) == "number" and tostring(math.floor(n)) or tostring(n)
end

while true do
    local names = detector.getOnlinePlayers()
    table.sort(names)

    local now = os.epoch("utc") / 1000
    local dt = now - lastTime
    lastTime = now

    local w = 4
    local rows = {}
    local newLast = {}

    for _, name in ipairs(names) do
        if #name > w then w = #name end

        local pos = detector.getPlayerPos(name)
        local x, y, z, v = "?", "?", "?", "0"

        if pos and pos.x then
            x, y, z = pos.x, pos.y, pos.z
            newLast[name] = {x, y, z}

            local p = last[name]
            if p and dt > 0 then
                local dx, dy, dz = x - p[1], y - p[2], z - p[3]

                v = math.sqrt(dx * dx + dy * dy + dz * dz) * 3.6 / dt
            end

            local oob = isOutOfBase(name, x, z)
            if oob ~= nil then
                if oob and not outOfBase[name] then
                    ntfy_api:notify(string.format("%s left his base", name), ntfyName)
                end
                outOfBase[name] = oob
            end

            local oor = math.abs(x) > worldRadius or math.abs(z) > worldRadius
            if oor and not outOfRange[name] then
                ntfy_api:notify(string.format("%s is out of %d world range", name, worldRadius), ntfyName)
            end
            outOfRange[name] = oor
        end

        rows[#rows + 1] = { name, x, y, z, v }
    end

    last = newLast

    term.clear()
    term.setCursorPos(1, 1)

    local fmt = "%-" .. w .. "s | %-6s | %-6s | %-6s | %-6s"
    print(string.format(fmt, "Name", "X", "Y", "Z", "km/h"))
    print(string.rep("-", w + 1) ..
    "+" .. string.rep("-", 8) .. "+" .. string.rep("-", 8) .. "+" .. string.rep("-", 8) .. "+" .. string.rep("-", 6))

    for _, r in ipairs(rows) do
        print(string.format(fmt, r[1], num(r[2]), num(r[3]), num(r[4]), num(r[5])))
    end

    sleep(time)
end
