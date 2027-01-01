-- Tim.lualua using lua = lua + lua
-- ❀ >---- ==[ParseArgs]== ----<❀ --

---Parses either a singl number, three numbers, or a Vector3 into a Vector3
---@param ... number|Vector3
---@return Vector3
---@overload fun(all: number): Vector3
---@overload fun(x: number, y: number, z: number): Vector3
---@overload fun(v: Vector3): Vector3
function parseArgs(...)
    return type(...) == "Vector3" and ... or select("#",...) == 1 and vec(...,...,...) or vec(...)
end

-- ❀ >---- ==[RNGVEC]== ----<❀ --
-- Math.random Vectors
-- Example usage:

-- rngVec(0.1) or rngVec(0.1,0.5,0.1) or rngVec(vec(0.1,0.5,0.1))

---Makes a random vector3
---example:
---rngVec(0.1) | rngvec(0.1,0.5,0.1) | rngVec(vec(0.1,0.5,0.1))
---@overload fun(all: number): Vector3
---@overload fun(x:number, y:number, z:number):Vector3
---@overload fun(v: Vector3): Vector3
function rngVec(...)
    return parseArgs(...):applyFunc(function(x) x = x * 100 return math.random(-x,x) / 100 end)
end

-- ❀ >---- ==[math.rngFloat]== ----<❀ --
-- math.random with floats
-- Example usage:

-- math.rngFloat(1.5,2.5)

---math.random with allows for float values
---@param min integer
---@param max integer
---@return number
function rngFloat(min,max)
    return math.random(min*10,max*10)/10
end

-- ❀ >---- ==[newUUID]== ----<❀ --
-- Generates a new UUID
-- Example usage:

-- local uuid = newUUID()

---Makes a new UUID
---@return string
function newUUID()
    return client.intUUIDToString(client.generateUUID())
end

-- ❀ >---- ==[trueTime]== ----<❀ --
-- Gets the trueTime mainly used for math.lerp()
-- Example usage:

-- math.lerp(oldPos,newPos,math.trueTime(12))

local LastTime
local Alpha = 0

events.RENDER:register(function()
    local now = client:getSystemTime()/1000
    local frameDt = math.min(now-(LastTime or now),0.1)
    LastTime = now

    Alpha = 1 - math.exp(-frameDt)
end,"Math.trueTime_Render")

---Gets the trueTime so math.lerp() is smooth
---@param time integer
---@return number
function math.trueTime(time)
    return Alpha * time
end

-- ❀ >---- ==[onState]== ----<❀ --
-- A tick event that turns off and on depending on the boolean (Kinda usefull?)
-- Example usage:

-- events.tick:onState(bool,ExampleFunction,ExampleFunctionName)
-- events.render:onState(bool,ExampleFunction,ExampleFunctionName)

---Makes an event based on the given boolean
---Note: A max of 1 can be made per type|name
---@param bool boolean
---@param func fun()
---@param name string
function figuraMetatables.Event.__index.onState(self,bool,func,name)
    assert(name ~= nil, "onState: No name given for "..name)
    assert(func ~= nil, "onState: No function given for "..name)
    if bool then
        if self:getRegisteredCount(name) >= 1 then return end
        self:register(func,name)
    else
        if self:getRegisteredCount(name) == 0 then return end
        self:remove(name)
    end
end

-- ❀ >---- ==[Delay]== ----<❀ --
-- Simple delay function
-- Example usage:

-- Delay(Delayed,20)

---Delay a function for a set amount of ticks
---@param Func fun()
---@param Time integer
function Delay(Func,Time)
    local tick = 0
    local id = newUUID()
    events.TICK:register(function ()
        tick = tick + 1
        if tick >= Time then
        events.tick:remove(id)
        Func()
        end
    end,id)
end

-- ❀ >---- ==[RunFor]== ----<❀ --
-- Run tick for a tick amount of time
-- Example useage:

-- RunFor(Runtick,60)

---Run a function for a set amount of ticks
---@param Func fun(tick:integer)
---@param Time integer
function runFor(Func,Time)
    local tick = 0
    local id = newUUID()
    events.tick:register(function()
    tick = tick + 1
    Func(tick)
        if tick % Time == 0 then
            events.tick:remove(id)
        end
    end,id)
end

-- ❀ >---- ==[vectors.parseString]== ----<❀ --
-- String to vector
-- Example useage:

-- vectors.parseString("{50,0.1,-50}")

---Parse a string to a vector
---@param str string
---@return Vector3
function figuraMetatables.VectorsAPI.__index.parseString(str)
    local ParsedNum = {}
    for num in str:gmatch("[-.%d]+") do
    ParsedNum[#ParsedNum + 1] = tonumber(num)
    end
    if #ParsedNum < 2 then return nil end 
    return vec(table.unpack(ParsedNum))
end

-- ❀ >---- ==[table.count]== ----<❀ --
-- returns the amount of values in a table
-- Example useage:

--[[
local table = {
        a = 1
        b = 2
    }
    
    table.count(table) -- returns 2
]]

---@param tbl table
---@return integer
function table.count(tbl)
    local count = #tbl
    if count > 0 then return count end
    for k,v in pairs(tbl) do
        count = count + 1
    end
    return count
end

-- ❀ >---- ==[deepCopy]== ----<❀ --
--Copies a part and all it's children
--Example useage:

--[[
    models.model.root:deepCopy():moveTo(models.model.root2)
]]

do
    local mt = figuraMetatables.ModelPart
    local oldIndex = mt.__index

    ---DeepCopies a parent and it's children
    ---@param part ModelPart
    ---@return ModelPart
    local function deepcopy(part)
        local copy = part:copy(part:getName())
        for _, child in ipairs(part:getChildren()) do
            copy:removeChild(child)
            deepcopy(child):moveTo(copy)
        end
        return copy
    end

    function mt.__index(self,key)
        return key == "deepCopy" and deepcopy or oldIndex(self,key)
    end
end

-- ❀ >---- ==[isColliding]== ----<❀ --
--Checks if the position is colliding with a block
--Example useage:

--[[
    isColliding(vec(0,0,0))
]]


---Checks if the object is colliding with a block
---@param pos Vector3
---@return boolean
function isColliding(pos)
    local block = world.getBlockState(pos)
    if block:isAir() then return false end
    if block:isFullCube() then return true end

    local shape = block:getOutlineShape()
    if not shape[1] then return false end

    ---@cast pos Vector3
    local offset = pos % 1
    return not not raycast:aabb(offset, offset, shape)
end

-- ❀ >---- ==[logOnce]== ----<❀ --
--Logs a value once unless the value changes
--(Basically only for debug)

--[[
    logOnce(player:isCrouching())
]]

---@type table<string,any>
local logged = {}

---@return string
local function traceback()
    return ({pcall(function() error("", 4) end)})[2]:match("stack traceback:.+$")
end

---Logs a value once unless changed
function logOnce(...)
    local source = traceback():match("%d+:.-(%d+):")
    if ... ~= logged[source] then
        log(...)
        logged[source] = ...
    end
end
printOnce = logOnce
