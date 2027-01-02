local file = io.open("test", "w")

if not file then return end
local array = {
    "hello",
    "world"
}

file:write(table.concat(array, "\n"))
file:close()