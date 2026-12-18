local function wait(t)
    local id = os.startTimer(t)
    repeat
        local e, i = os.pullEventRaw()
    until e == "timer" and i == id
end

while true do
    pcall(function()
        local function a() shell.run("/bin/pingpong.lua") end
        local function b() shell.run("/bin/kuma-client.lua") end
        parallel.waitForAny(a, b)
    end)

    wait(1)
end