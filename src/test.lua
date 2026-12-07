local detector = peripheral.find("playerDetector")

while true do
    local on = false

    for _, name in ipairs(detector.getPlayersInRange(500)) do
        if name == "JoniDev" then
            on = true
        end
    end
    
    redstone.setOutput("back", on)

    sleep(1)
end