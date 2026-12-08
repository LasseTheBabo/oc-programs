local peers = require("peers")

local timeout = 1
local interval = 0.5
local protocol = "mesh_hb"
local side = "bottom"

peripheral.find("modem", rednet.open)

local lastSeen = {}

for _, id in ipairs(peers) do
    if id ~= os.getComputerID() then
        lastSeen[id] = os.clock()
    end
end

local timer = os.startTimer(interval)

local function check()
    local now = os.clock()
    local missing = {}

    for id, t in pairs(lastSeen) do
        local down = (now - t) > timeout

        if down then
            missing[#missing + 1] = id
        end
    end

    if side then
        redstone.setOutput(side, #missing == 0)
    end
end

while true do
    local e, id, msg, p = os.pullEvent()

    if e == "rednet_message" and p == protocol then
        if lastSeen[id] then
            lastSeen[id] = os.clock()
        end
    elseif e == "timer" and id == timer then -- timer id not computer id
        rednet.broadcast("hb", protocol)
        timer = os.startTimer(interval)
        check()
    end
end