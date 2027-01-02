-- normally i dont do comments/documentation
-- but with this shit i will forget what the fuck is going on in two weeks

local component = require("component")
local fs = require("filesystem")
local term = require("term")
local gpu = component.gpu

-- settings
local fov = 90
local distance = 160
local strength = 0.6
local width, height, centerX, centerY, f
local radius, zNear, zFar
local offsetX, offsetY
local image = {}
local ramp = ".:-=+*#%@"
local imagePath = "/home/image"
local frameDir = "/tmp/frames"

local function cleanError(msg)
    term.clear()
    term.write(msg)
    os.exit()
end

local function updateSettings(newFov, newDistance, densityStrength)
    fov = newFov
    distance = newDistance
    strength = densityStrength

    width, height = gpu.getViewport()
    centerX, centerY = width / 2, height / 2
    f = width / (2 * math.tan(math.rad(fov) / 2))
    radius = #image[1] / 2
    distance = distance
    zNear, zFar = distance - radius, distance + radius

    offsetX = math.floor(centerX - #image[1] / 2)
    offsetY = math.floor(centerY - #image / 2)
end

local function loadImage(path)
    image = {}
    for line in io.lines(path) do
        table.insert(image, line)
    end

    updateSettings(fov, distance, strength)
end

-- matrix multiplication
local function matmul(m1, m2)
    local mtx = {}

    for i = 1, #m1 do
        mtx[i] = {}
        for j = 1, #m2 do
            local num = 0
            for n = 1, #m1[1] do
                num = num + m1[i][n] * m2[n][j]
            end

            mtx[i][j] = num
        end
    end

    return mtx
end

-- rotation matrix around Y axis
local function rotY(m, a)
    a = math.rad(a)

    local r = {
        { math.cos(a), 0, -math.sin(a) },
        { 0,           1, 0 },
        { math.sin(a), 0, math.cos(a) }
    }

    return matmul(m, r)
end

-- move a 1x3 matrix (point) by x, y, and z
local function transform(p, a, b, c)
    local point = p[1]
    return { { point[1] + a, point[2] + b, point[3] + c } }
end

local function caculateFrames()
    if not fs.exists(frameDir) then fs.makeDirectory(frameDir) end

    if not fs.isDirectory(frameDir) then cleanError(frameDir .. " isn't a directory") end

    for frame = 1, 360 do
        gpu.set(1, 1, string.format("Calculating frame %d...", frame))

        -- screen buffer because printing lines is faster than setting pixels
        local screen, depth = {}, {}
        for row = 1, height do
            screen[row], depth[row] = {}, {}
            for col = 1, width do
                screen[row][col] = " "
                depth[row][col] = math.huge
            end
        end

        for Y, line in ipairs(image) do
            for X = 1, #line do
                local c = line:sub(X, X)
                if c ~= " " then
                    local base = ramp:find(c, 1, true) or 5 -- unknown char is middle ('+')
                    -- transform and rotate the matrix without distance
                    local preRot = transform({ { X + offsetX, Y + offsetY, 0 } }, -centerX, -centerY, 0)
                    local rotated = rotY(preRot, frame)
                    local p = transform(rotated, centerX, centerY, distance)
                        [1] -- image at z=0 is boring so move it by d
                    local z = p[3]

                    if z > 0 then -- only in front of the camera; camera is at (0, 0, 0)
                        -- do da thing with distance
                        local x = math.floor(f * (p[1] - centerX) / z + centerX + 0.5)
                        local y = math.floor(f * (p[2] - centerY) / z + centerY + 0.5)

                        -- only push visible pixels
                        if x >= 1 and x <= width and y >= 1 and y <= height and z < depth[y][x] then
                            depth[y][x] = z                        -- push nearest z

                            local t = (z - zNear) / (zFar - zNear) -- normalized z (0 to 1)
                            t = math.max(0, math.min(1, t))

                            local scale = 1 + strength * (1 - 2 * t)
                            local i = math.floor(base * scale + 0.5) -- image density and pixel distance together
                            local i = math.max(1, math.min(#ramp, i))
                            screen[y][x] = ramp:sub(i, i)
                        end
                    end
                end
            end
        end

        -- not enough memory?
        -- use hdd as ram :P
        for row = 1, height do
            screen[row] = table.concat(screen[row])
        end

        local path = fs.concat(frameDir, tostring(frame))
        local file, r = io.open(path, "w")
        if not file then
            cleanError(string.format("couldn't open %s: %s", path, r))
            return
        end

        local ok, err = file:write(table.concat(screen, "\n"))
        if not ok then cleanError("write failed: " .. tostring(err)) end
        file:close()
        os.sleep(0)
    end
end

loadImage(imagePath)
caculateFrames()

local frame = 1
term.clear()
while true do
    local row = 1
    for line in io.lines(fs.concat(frameDir, tostring(frame))) do
        gpu.set(1, row, line)
        row = row + 1
    end

    frame = frame + 1
    os.sleep(0)
end
