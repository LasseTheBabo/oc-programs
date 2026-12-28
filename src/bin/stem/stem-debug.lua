local event = require("event")
local stem = require("stem")

local util = require("util")

local domain = util.load("etc/stem-domain.env")
local channel = "debug"
local t = 5

local function onMessage(_, _, ch, msg)
    print(ch, msg)
end

event.listen("stem_message", onMessage)

local server = stem.connect(domain)

server:subscribe(channel)

server:send(channel, "hello")
server:send(channel, string.format("waiting %d seconds", t))
os.sleep(t)
server:send(channel, "bye")


server:unsubscribe(channel)
server:disconnect()
event.ignore("stem_message", onMessage)
