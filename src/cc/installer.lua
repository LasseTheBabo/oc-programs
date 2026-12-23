-- fuck you, im too lazy to not do it with cc commands
local commands = {
    "wget https://raw.githubusercontent.com/LasseTheBabo/oc-programs/refs/heads/master/src/cc/lpm.lua /bin/lpm.lua",
    "/bin/lpm.lua update lpm"
}

local templates = {
    ["tracker"] = {
        "/bin/lpm.lua update player-tracker",
        "/bin/lpm.lua update pingpong",
        "/bin/lpm.lua update startup",
    },
    ["detector"] = {
        "/bin/lpm.lua update player-detector",
        "/bin/lpm.lua update pingpong",
        "/bin/lpm.lua update startup",
    },
    ["kuma"] = {
        "/bin/lpm.lua update kuma-client",
        "/bin/lpm.lua update pingpong",
        "/bin/lpm.lua update startup",
    }
}

for _, cmd in ipairs(commands) do
    shell.run(cmd)
end

local template = ...

if templates[template] then
    for _, cmd in ipairs(templates[template]) do
        shell.run(cmd)
    end
end