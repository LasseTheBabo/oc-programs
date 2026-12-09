local util = require("/lib/util")

local M = {}
M.__index = M

-- bloated but idgaf
function M.new(options)
    local url, r = util.load(options.url_path)
    if not url then return url, r end

    local topic, r = util.load(options.topic_path)
    if not topic then return topic, r end

    local self = setmetatable({}, M)
    self.url = url:gsub("/+$", "")
    self.topic = topic

    return self
end

function M:notify(message, title, priority)
    local headers = {}
    if title then headers["Title"] = title end
    if priority then headers["Priority"] = title end

    local result, r, failResult = http.post(
        string.format("%s/%s", self.url, self.topic),
        message,
        headers
    )

    if not result then
        if failResult then
            r = string.format("%s (HTTP %d)", tostring(r), failResult.getResponseCode())
            failResult.close()
        end
        return false, r
    end

    result.close()
    return true
end

return M