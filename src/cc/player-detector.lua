local ntfy = require("ntfy")

local detector = peripheral.find("playerDetector")

local side = "back"
local range = 500
local log_path = "/detector.log"
local blacklist = {
    ["JoniDev"] = true
}

local handler, r = io.open(log_path, "a")
if not handler then
    print(r)
    return
end

local ntfy_api, r = ntfy.new({
    url_path = "/url.env",
    topic_path = "/topic.env"
})

if not ntfy_api then
    print(r)
    return
end

local last_player

while true do
    local on = true
    local player

    for _, name in ipairs(detector.getPlayersInRange(range)) do
        if blacklist[name] then
            on = false
            player = name
        end
    end

    redstone.setOutput(side, on)

    if player and not last_player then
        local pos = detector.getPlayerPos(player)
        local msg = string.format("%s in %dm range: (x=%d, y=%d, z=%d)\n", player, range, pos.x, pos.y, pos.z)

        ntfy_api:notify(msg)
        handler:write(msg)
        handler:flush()
    end

    if not player and last_player then
        local msg = string.format("%s no longer in %dm range\n", last_player, range)
        
        handler:write(msg)
        handler:flush()
    end

    last_player = player
    sleep(1)
end
