local util = require("/lib/util")

local url = util.load("/etc/kuma-url.env")

while true do
    local on = false
    for _, side in ipairs(redstone.getSides()) do
        if redstone.getInput(side) then
            on = true
        end
    end

    if on then http.get(url) end
    sleep(30)
end
