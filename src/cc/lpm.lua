local bin = "/bin/"
local lib = "/lib/"
local autorun = "/etc/rc.d/"
local startup = "startup"
local database = "/etc/lpm.db"
local repo = "https://raw.githubusercontent.com/LasseTheBabo/oc-programs/refs/heads/master/src/"

local packages = {
    ["kuma-client"] = {
        deps = {
            "util"
        },
        files = {
            ["cc/kuma-client.lua"] = bin
        },
        autorun = true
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
        },
        autorun = true
    },
    ["player-detector"] = {
        deps = {
            "ntfy"
        },
        files = {
            ["cc/player-detector.lua"] = bin
        },
        autorun = true
    },
    ["player-tracker"] = {
        deps = {
            "ntfy"
        },
        files = {
            ["cc/player-tracker.lua"] = bin
        },
        autorun = true
    },
    ["startup"] = {
        files = {
            ["cc/startup.lua"] = startup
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
-- nvm lpm shouldnt run on dependencies
local function loadDb()
    if not fs.exists(database) then return {} end
    local f = fs.open(database, "r")
    if not f then return {} end
    local data = textutils.unserialize(f.readAll())
    f.close()
    return type(data) == "table" and data or {}
end

local function saveDb(db)
    fs.makeDir(fs.getDir(database))
    local f = fs.open(database, "w")
    f.write(textutils.serialize(db))
    f.close()
end

local db = loadDb()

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

    if db[name] and not force then
        if name == originalName then print(name .. " is already installed") end
        return true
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

    local installedFiles = {}
    local autorun_path
    for url_path, local_path in pairs(pkg.files) do
        local url = (pkg.repo or repo) .. url_path
        local file_name = url_path:match("[^/]+$")
        local path = local_path .. file_name
        autorun_path = autorun .. file_name

        if local_path == startup then path = "/startup.lua" end
        if pkg.autorun then
            io.open(autorun_path, "w"):write("shell.run(\"" .. path .. "\", ...)"):close()
        end

        print(string.format("downloading %s -> %s", name, path))
        local success, r = download(url, path)
        if not success then
            return false, string.format("failed to download %s: %s", path, r)
        end
        table.insert(installedFiles, path)
    end

    db[name] = {
        files = installedFiles,
        deps = pkg.deps or {},
        explicit = (name == originalName) or (db[name] and db[name].explicit) or false,
        autorun = autorun_path or "-"
    }

    saveDb(db)

    if name == originalName and pkg.post then
        for _, cmd in ipairs(pkg.post) do
            shell.run(cmd)
            print(cmd)
        end
    end

    return true
end

local function dependents(name) -- reverse deps
    local out = {}

    for n, entry in pairs(db) do
        for _, d in ipairs(entry.deps) do
            if d == name then table.insert(out, n) end
        end
    end

    return out
end

local commands = {}

commands["list"] = function()
    local names = {}
    for name in pairs(db) do table.insert(names, name) end

    table.sort(names) -- mhhh autistic sorting

    for _, name in ipairs(names) do
        print(name .. (db[name].explicit and "" or " (dep)"))
    end

    return true
end

commands["info"] = function(pkg)
    local e = db[pkg]
    if not e then return false, pkg .. " is not installed" end

    print("files: " .. table.concat(e.files, ", "))
    print("deps: " .. table.concat(e.deps, ", "))
    print("autorun: " .. e.autorun)

    return true
end

commands["remove"] = function(pkg) -- purge yo ass
    local e = db[pkg]
    if not e then return false, pkg .. " is not installed" end

    local users = dependents(pkg)
    if #users > 0 then
        return false, "required by: " .. table.concat(users, ", ")
    end

    for _, path in ipairs(e.files) do
        if fs.exists(path) then fs.delete(path) end
    end

    if e.autorun then
        if fs.exists(e.autorun) then fs.delete(e.autorun) end
    end

    db[pkg] = nil
    saveDb(db)

    return true
end

commands["install"] = function(pkg)
    return install(pkg, false, pkg)
end

commands["update"] = function(pkg)
    if pkg == "*" then
        for n in pairs(db) do
            if not install(n, true, n) then return false end
        end

        return true
    end
    return install(pkg, true, pkg)
end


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
    local success, r = commands[command](pkg)
    if not success then
        print("error: " .. tostring(r))
        return
    end
end
