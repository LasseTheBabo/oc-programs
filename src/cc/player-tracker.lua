local detector = peripheral.find("playerDetector")

local lastRows = {}

local time = 2

while true do
    local names = detector.getOnlinePlayers()
    table.sort(names)

    local w = 4
    local rows = {}
    for _, name in ipairs(names) do
        if #name > w then w = #name end
        local pos = detector.getPlayerPos(name)
        local x, y, z, v = "?", "?", "?", "0"

        if pos and pos.x then
            x, y, z = math.floor(pos.x), math.floor(pos.y), math.floor(pos.z)

            for _, row in ipairs(lastRows) do
                if row[1] == name then
                    local dx = pos.x - row[2]
                    local dy = pos.y - row[3]
                    local dz = pos.z - row[4]

                    v = math.floor(math.sqrt(dx*dx + dy*dy + dz*dz)) / time
                end
            end
        end

        rows[#rows + 1] = { name, x, y, z, v }
    end

    term.clear()
    term.setCursorPos(1, 1)

    local fmt = "%-" .. w .. "s | %-6s | %-6s | %-6s | %-6s"
    print(string.format(fmt, "Name", "X", "Y", "Z", "v"))
    print(string.rep("-", w + 1) .. "+" .. string.rep("-", 8) .. "+" .. string.rep("-", 8) .. "+" .. string.rep("-", 8) .. string.rep("-", 8))

    for _, r in ipairs(rows) do
        print(string.format(fmt, r[1], tostring(r[2]), tostring(r[3]), tostring(r[4]), tostring(r[5])))
    end

    lastRows = rows
    sleep(time)
end