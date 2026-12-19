local function wait(t)
    local id = os.startTimer(t)
    repeat
        local e, i = os.pullEventRaw()
    until e == "timer" and i == id
end

while true do
    pcall(function()
        local database = "/etc/lpm.db"
        if fs.exists(database) then
            local f = fs.open(database, "r")
            local data = textutils.unserialize(f.readAll())
            local db =  type(data) == "table" and data or {}

            for n in pairs(db) do
                shell.run(string.format("/bin/lpm.lua update %s", n))
            end
        end

        local function a() shell.run("/bin/pingpong.lua") end
        local function b() shell.run("/bin/kuma-client.lua") end
        parallel.waitForAny(a, b)
    end)

    wait(1)
end