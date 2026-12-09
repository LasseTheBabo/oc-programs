local function a() shell.run("/bin/pingpong.lua") end
local function b() shell.run("/bin/kuma-client.lua") end
parallel.waitForAny(a, b)
