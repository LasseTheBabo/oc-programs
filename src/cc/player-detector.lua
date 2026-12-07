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

local player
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
        handler:write(string.format("%s in %dm range: (x=%d, y=%d, z=%d)\n", player, range, pos.x, pos.y, pos.z))
        handler:flush()
    end

    if not player and last_player then
        handler:write(string.format("%s no longer in %dm range\n", last_player, range))
        handler:flush()
    end

    last_player = player
    sleep(1)
end
