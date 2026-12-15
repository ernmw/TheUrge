--[[
SkibidiNeeds for OpenMW.
Copyright (C) 2026 Erin Pentecost

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU Affero General Public License as
published by the Free Software Foundation, either version 3 of the
License, or (at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU Affero General Public License for more details.

You should have received a copy of the GNU Affero General Public License
along with this program.  If not, see <https://www.gnu.org/licenses/>.
]]
local settings   = require("scripts.SkibidiNeeds.settings.settings")
local gurgle        = require("scripts.SkibidiNeeds.gurgle")
local MOD_NAME   = require("scripts.SkibidiNeeds.ns")
local input      = require("openmw.input")
local animation = require('openmw.animation')
local interfaces = require("openmw.interfaces")
local core          = require("openmw.core")
local camera = require('openmw.camera')
local pself      = require("openmw.self")
local util          = require("openmw.util")
local types      = require("openmw.types")
local AnimationController = interfaces.AnimationController

local SAFE_FULLNESS = 50
local MAX_FULLNESS = 150

local persist           = {
    fullness = 0,
    cursed = false,
}

local function onInit(initData)
    if initData ~= nil then
        persist = initData
    end
end
local function onLoad(data)
    if data ~= nil then
        persist = data
    end
end
local function onSave()
    return persist
end

local function normalizedUnsafeMagnitude()
    if persist.fullness < SAFE_FULLNESS then
        return 0
    end
    return (persist.fullness - SAFE_FULLNESS) / (MAX_FULLNESS - SAFE_FULLNESS)
end

local function getRecord(entity)
    return entity.type.records[entity.recordId]
end

local function evacuate(accident)
    settings.debugPrint("evacuated. accident="..tostring(accident))
    persist.fullness = 0
    if accident then
        --- TODO: apply curse
    end
end

local function cleaned()
    settings.debugPrint("cleaned")
end

local function onConsume(item)
    if settings.admin.disable then
        return
    end
    local adjustedWeight = 0
    local rec = getRecord(item)
    if types.Potion.objectIsInstance(item) then
        adjustedWeight = rec.weight * settings.gameplay.potionpenalty
    elseif types.Ingredient.objectIsInstance(item) then
        adjustedWeight = rec.weight * settings.gameplay.ingredientpenalty
    end

    local full = persist.fullness > SAFE_FULLNESS

    if full then
        gurgle.playGurgle()
    end

    persist.fullness = persist.fullness + adjustedWeight

    if full and settings.gameplay.fullaccident > 0 then
        settings.debugPrint("risky consume")
        local chance = settings.gameplay.fullaccident * normalizedUnsafeMagnitude()
        if math.random() < chance then
            evacuate(true)
        end
    end
end


local jumpGurgleKeys = {["start"] = true, ["stop"] = true}
interfaces.AnimationController.addTextKeyHandler("jump", function(groupname, key)
    if settings.admin.disable or (settings.gameplay.jumpaccident == 0) then
        return
    end
    if groupname == "jump" and jumpGurgleKeys[key] then
        if persist.fullness > SAFE_FULLNESS then
            settings.debugPrint("risky jump")
            gurgle.playGurgle()
            if key == "stop" then
                local chance = settings.gameplay.jumpaccident * normalizedUnsafeMagnitude()
                if math.random() < chance then
                    evacuate(true)
                end
            end
        end
    end
end)

interfaces.AnimationController.addTextKeyHandler('idleswim', function(groupname, key)
    if settings.admin.disable then
        return
    end
    cleaned()
end)

--[[
key	Event
skibUrge	start
skibUrge	stop
skibRun	start
skibRun	loop start
skibRun	loop stop
skibRun	stop
]]
interfaces.AnimationController.addTextKeyHandler("runforward", function(groupname, key)
    if settings.admin.disable or (not settings.gameplay.animation) then
        return
    end
    if groupname == "runforward" then
        if persist.fullness > SAFE_FULLNESS and types.Actor.getStance(pself) == types.Actor.STANCE.Nothing then
            settings.debugPrint("runforward - groupname:"..groupname.." - key:"..key)
            if key == "start" then
                settings.debugPrint("override runforward start")
                AnimationController.playBlendedAnimation("skibRun", {
                    priority = animation.PRIORITY.Hit,
                    speed = 1,
                    blendMask = animation.BLEND_MASK.All,
                    loops = 1,
                    startKey = "start",
                    stopkey = "loop start"
                })
            elseif key == "loop start" then
                settings.debugPrint("override runforward loop start")
                gurgle.playGurgle()
                AnimationController.playBlendedAnimation("skibRun", {
                    priority = animation.PRIORITY.Hit,
                    speed = 1,
                    blendMask = animation.BLEND_MASK.All,
                    loops = 1,
                    startKey = "loop start",
                    stopkey = "loop end"
                })
            elseif key == "stop" then -- "stop" key isn't seen when running stops.
                animation.cancel(pself, "skibRun") -- cancel doesn't work
            end
        end
    end
end)

--- replace idle1 with oopsy animation
interfaces.AnimationController.addTextKeyHandler("idle", function(groupname, key)
    if settings.admin.disable or (not settings.gameplay.animation) then
        return
    end
    if groupname == "idle" then
        if persist.fullness > SAFE_FULLNESS then
            if key == "start" then
                if input.getRangeActionValue("MoveForward") == 0 and
                    input.getRangeActionValue("MoveBackward") == 0 and
                    input.getRangeActionValue("MoveLeft") == 0 and
                    input.getRangeActionValue("MoveRight") == 0 then
                    settings.debugPrint("override idle start")
                    gurgle.playGurgle()
                    animation.cancel(pself, "skibRun") -- cancel doesn't work
                    AnimationController.playBlendedAnimation("skibUrge", {
                        priority = animation.PRIORITY.Jump,
                        speed = 1,
                        blendMask = animation.BLEND_MASK.All,
                        loops = 1,
                    })
                end
            end
        end
    end
end)


--- rest detection
local restStartTime = nil
local function UiModeChanged(data)
    if data.newMode == "Rest" then
        restStartTime = core.getGameTime()
    elseif data.oldMode == "Rest" and restStartTime then
        local elapsedSeconds = core.getGameTime() - restStartTime
        if elapsedSeconds >= 3600 then
            -- rested for at least one hour
            settings.debugPrint("rested")
            evacuate(false)
            cleaned()
        end
        restStartTime = nil
    end
end

return {
    eventHandlers = {
        UiModeChanged = UiModeChanged,
    },
    engineHandlers = {
        onConsume = onConsume,
        onInit = onInit,
        onLoad = onLoad,
        onSave = onSave,
    },
}
