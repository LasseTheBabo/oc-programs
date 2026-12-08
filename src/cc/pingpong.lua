local ntfy = require("ntfy")
local peers = require("peers")

local timeout = 1
local interval = 0.5
local protocol = "mesh_hb"
local me = os.getComputerID()
local side = "bottom"

peripheral.find("modem", rednet.open)

local ntfy_api, r = ntfy.new({
    url_path = "/url.env",
    topic_path = "/topic.env"
})
if not ntfy_api then error(r) end

local lastSeen = {}
local claimed = {}
local notifyAt = {}

local total = 0

for _, id in ipairs(peers) do
    if id ~= me then
        lastSeen[id] = os.clock()
        total = total + 1
    end
end

local timer = os.startTimer(interval)

local function check()
    local now = os.clock()
    local down = {}
    local alive = { me }

    for id, t in pairs(lastSeen) do
        if now - t > timeout then
            down[#down + 1] = id
        else
            alive[#alive + 1] = id
            claimed[id] = nil
            notifyAt[id] = nil
        end
    end

    if #alive * 2 <= total then return end

    table.sort(alive)
    local rank = 0
    for i, id in ipairs(alive) do
        if id == me then
            rank = i - 1
        end
    end

    for _, id in ipairs(down) do
        if not claimed[id] then
            notifyAt[id] = notifyAt[id] or now + rank
            if now >= notifyAt[id] then
                claimed[id] = true
                rednet.broadcast({ t = "claim", id = id}, protocol)
                ntfy_api:notify(string.format("Computer %d stopped responding. Send by %d", id, me), "Ping Mesh")
            end
        end
    end

    if side then
        redstone.setOutput(side, #down == 0)
    end
end

while true do
    local e, id, msg, p = os.pullEvent()
    print(e, id, msg, p)
    if e == "rednet_message" and p == protocol and type(msg) == "table" then
        if lastSeen[id] then
            lastSeen[id] = os.clock()
        end

        if msg.t == "claim" and lastSeen[msg.id] then
            claimed[msg.id] = true
        end
    elseif e == "timer" and id == timer then -- timer id not computer id
        rednet.broadcast({ t = "hb" }, protocol)
        timer = os.startTimer(interval)
        check()
    end
end