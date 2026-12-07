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

local on = false
local last_on = false

while true do
    on = true
    local player = ""

    for _, name in ipairs(detector.getPlayersInRange(range)) do
        if blacklist[name] then
            on = false
            player = name
        end
    end

    redstone.setOutput(side, on)

    if on and not last_on then
        handler:write(string.format("%s in %dm range\n", player, range))
        handler:flush()
    end

    if not on and last_on then
        handler:write(string.format("%s no longer in %dm range\n", player, range))
        handler:flush()
    end

    last_on = on
    sleep(1)
end
