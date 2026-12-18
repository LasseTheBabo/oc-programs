local bin = "/bin/"
local lib = "/lib/"
local autorun = "autorun"
local database = "/etc/lpm.db"
local repo = "https://raw.githubusercontent.com/LasseTheBabo/oc-programs/refs/heads/master/src/"

local packages = {
    ["kuma-client"] = {
        deps = {
            "util"
        },
        files = {
            ["cc/kuma-client.lua"] = bin
        }
    },
    ["lpm"] = {
        files = {
            ["cc/lpm.lua"] = bin
        }
    },
    ["pingpong"] = {
        deps = {
            "ntfy"
        },
        files = {
            ["cc/pingpong.lua"] = bin
        }
    },
    ["player-detector"] = {
        deps = {
            "ntfy"
        },
        files = {
            ["cc/player-detector.lua"] = bin
        }
    },
    ["player-tracker"] = {
        deps = {
            "ntfy"
        },
        files = {
            ["cc/player-tracker.lua"] = bin
        }
    },
    ["startup"] = {
        files = {
            ["cc/startup.lua"] = autorun
        }
    },

    ["ntfy"] = {
        deps = {
            "util"
        },
        files = {
            ["cc/ntfy.lua"] = lib
        }
    },
    ["util"] = {
        files = {
            ["libs/util.lua"] = lib
        }
    }
}

-- move this shit to a lib for future things?
local function loadDb()
    if not fs.exists(database) then return {} end
    local f = fs.open(database, "r")
    local data = textutils.unserialize(f.readAll())
    return type(data) == "table" and data or {}
end

local function saveDb()
    fs.makeDir(fs.getDIr(database))
    local f = fs.open(database, "w")
    f.write(textutils.serialize(database))
    f.close()
end

local function download(url, path)
    if not url then return url, "invalid url" end
    if not path then return path, "invalid path" end

    local success, result = pcall(function()
        local h, r = http.get(url, nil, true)
        if not h then error(r or "request failed", 0) end

        local data = h.readAll()
        h.close()
        return data
    end)
    if not success then return false, result end

    local dir = fs.getDir(path)
    if dir and not fs.exists(dir) then
        local ok, r = pcall(fs.makeDir, dir)
        if not ok then return false, r end
    end

    local file, r = io.open(path, "wb")
    if not file then return file, r end

    file:write(result)
    file:close()

    return true
end

local function install(name, force, originalName)
    local pkg = packages[name]

    if not pkg then
        return false, string.format("package \"%s\" not found", name)
    end


    local dependencies = pkg.deps
    if dependencies then
        for _, dependency in ipairs(dependencies) do
            local success, r = install(dependency, force)
            if not success then
                return false, string.format("failed to install %s: %s", dependency, r)
            end
        end
    end

    for url_path, local_path in pairs(pkg.files) do
        local url = (pkg.repo and pkg.repo or repo) .. url_path
        local path = local_path .. url_path:match("[^/]+$")
        if local_path == autorun then path = "/startup.lua" end

        if force or not fs.exists(path) then
            print(string.format("downloading %s -> %s", name, path))
            local success, r = download(url, path)
            if not success then
                return false, string.format("failed to download %s: %s", path, r)
            end
        end
    end

    if name == originalName and pkg.post then
        for _, cmd in ipairs(pkg.post) do
            shell.run(cmd)
            print(cmd)
        end
    end

    return true
end

local commands = {
    ["install"] = function(pkg)
        return install(pkg, false, pkg)
    end,

    ["update"] = function(pkg)
        return install(pkg, true, pkg)
    end
}

local function help()
    local list = {}
    for cmd in pairs(commands) do table.insert(list, cmd) end
    table.sort(list)

    print(string.format("usage: lpm [%s] <pkg-name>", table.concat(list, "|")))
end

local command, pkg = ...

if not commands[command] then
    help()
    return
else
    if not pkg then
        print("pkg needed")
        help()
        return
    end

    local success, r = commands[command](pkg)
    if not success then
        print("error: " .. tostring(r))
        return
    end
end
