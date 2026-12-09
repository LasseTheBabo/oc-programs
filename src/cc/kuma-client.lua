local util = require("/lib/util")

local url, r = util.load("/etc/kuma-url.env")
if not url then error(r) end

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
