local bin = "/bin/"
local lib = "/lib/"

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