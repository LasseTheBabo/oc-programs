local lpm = "/bin/lpm.lua"
local database = "/etc/lpm.db"
local rc = "/etc/rc.d"

local function wait(t)
    local id = os.startTimer(t)
    repeat
        local e, i = os.pullEventRaw()
    until e == "timer" and i == id
end

local function loadDb()
    if not fs.exists(database) then return {} end
    local f = fs.open(database, "r")
    if not f then return {} end
    local data = textutils.unserialize(f.readAll())
    f.close()
    return type(data) == "table" and data or {}
end

local function updateAll()
    if not fs.exists(lpm) then return end

    for n in pairs(loadDb()) do
        print(string.format("-- updating %s --", n))
        shell.run(string.format("%s update %s", lpm, n))
    end
end

local function service(path)
    while true do
        print("starting " .. path)
        shell.run(path)
        wait(1)
    end
end

updateAll()

while true do
    local ok, r = pcall(function()
        local tasks = {}
        if fs.isDir(rc) then
            for _, name in ipairs(fs.list(rc)) do
                local path = fs.combine(rc, name)
                if not fs.isDir(path) then
                    table.insert(tasks, function() service(path) end)
                end
            end
        end

        if #tasks > 0 then parallel.waitForAll(table.unpack(tasks)) end
    end)

    if not ok then print("error in startup: ", r) end

    wait(1)
end
