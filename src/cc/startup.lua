while true do
    pcall(function()
        local function a() shell.run("/bin/pingpong.lua") end
        local function b() shell.run("/bin/kuma-client.lua") end
        parallel.waitForAny(a, b)
    end)

    local id = os.startTimer(1)
    repeat
        local e, i = os.pullEventRaw()
    until e == "timer" and i == id
end