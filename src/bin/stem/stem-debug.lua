-- modified from https://gitlab.com/UnicornFreedom/stem

local event = require('event')
local stem = require('stem')

local util = require("util")

local domain = util.load("etc/stem-domain.env")
local channel = "debug"
local t = 5

local server = stem.connect(domain)

server:subscribe(channel)

server:send(channel, "hello")

--while true do
--  local name, channel_id, message = event.pull('stem_message')
--  if name ~= nil then
--    print(channel_id, message)
--  end
--end

-- ...or register a listener
event.listen('stem_message', function(_, _, channel_id, message)
  print(channel_id, message)
end)

-- you can also send message to the channel
server:send(channel, string.format('waiting %d seconds', t))
os.sleep(t)

server:send(channel, "bye")


-- unsubscribe from channel events
server:unsubscribe(channel)
event.ignore("stem_message")

-- and completely close the connection to the STEM server
server:disconnect()
