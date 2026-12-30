# Tim.lualua.lua
Lua helper functions

# Documentations/Functions

## parseArgs
Parses either a single number, three numbers, or a Vector3 into a Vector3
```lua
parseArgs(0.1)
parseArgs(0.1,0.5,0.1)
parseArgs(vec(0.5,0.5,0.1))
```

## rngVec
math.random vector3
```lua
rngVec(0.1)
rngVec(0.1,0.5,0.1)
rngVec(vec(0.1,0.5,0.1))
```

## rngFloat
math.random with allows for float values
```lua
rngFloat(0.1,0.8)
```

## newUUID
returns uuid...
```lua
local id = newUUID()
```

## math.trueTime
(I'm gonna be real idk what this 100% does cuz I joinked it from somewhere)
Returns the trueTime regardless of the time between ticks/delta time/framespeed

```lua
function events.render()
models:math.lerp(models;getPos(),vec(0,0,0),math.truetime(16))
end
```

## onState
Registeres/unRegisteres a tick based on a boolean

```lua
events.tick:onState(true,function() log("HI HI HI") end,"h111ii")
```

## Delay
Delays a function for a set amount of ticks

```lua
Delay(function() log("Hi mom!") end,20)
```

## runFor
Runs a function for a set amount of ticks

```lua
runFor(function(tick) log(tick) end,20)
```

## vectors.parseString
Parses a string to a vector

```lua
vectors.parseString("123,-5434,2323")
vectors.parseString("{532,-50}")
```

## table.count
Counts a table (mainly for debugging ngl)

```lua
testtable = {
a = 2,
b = 4,
}

table.count(testtable)
```

## ModelPart:deepCopy

```lua
  models.model:deepCopy()
```

## isColliding
If vector3 is inside of a block

```lua
isColliding(vec(0,0,0))
```

## logOnce
Logs a value once unless value changed

```lua
function events.tick()
  logOnce(player:isCrouching())
end
```


