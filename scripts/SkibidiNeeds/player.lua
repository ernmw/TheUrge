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
local keytrack          = require("scripts.SkibidiNeeds.keytrack")
local gurgle   = require("scripts.SkibidiNeeds.gurgle")
local MOD_NAME   = require("scripts.SkibidiNeeds.ns")
local input      = require("openmw.input")
local interfaces = require("openmw.interfaces")
local core       = require("openmw.core")
local pself      = require("openmw.self")
local util       = require("openmw.util")
local types      = require("openmw.types")

local SAFE_FULLNESS = 100
local MAX_FULLNESS = 100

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


local function getRecord(entity)
    return entity.type.records[entity.recordId]
end

local function evacuate(accident)
    persist.fullness = 0
    if accident then
        --- TODO: apply curse
    end
end

local function cleaned()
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
        local chance = settings.gameplay.fullaccident * (persist.fullness - SAFE_FULLNESS) / MAX_FULLNESS
        if math.random() < chance then
            evacuate(true)
        end
    end
end


local jumpGurgleKeys = {["loop start"] = true, ["loop stop"] = true}
-- react to the spellcast release textkey
interfaces.AnimationController.addTextKeyHandler("jump", function(groupname, key)
    if settings.admin.disable or (settings.gameplay.jumpaccident == 0) then
        return
    end
    if groupname == "jump" and jumpGurgleKeys[key] then
        if persist.fullness > SAFE_FULLNESS then
            gurgle.playGurgle()
            if key == "stop" then
                local chance = settings.gameplay.jumpaccident * (persist.fullness - SAFE_FULLNESS) / MAX_FULLNESS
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
    print("idleswim - " .. groupname .. " : " .. key)
    cleaned()
end)

local restStartTime = nil
local function UiModeChanged(data)
    if data.newMode == "Rest" then
        restStartTime = core.getGameTime()
    elseif data.oldMode == "Rest" and restStartTime then
        local elapsedSeconds = core.getGameTime() - restStartTime
        if elapsedSeconds >= 3600 then
            -- rested for at least one hour
            evacuate(false)
            cleaned()
        end
        restStartTime = nil
    end
end

local keys = {
    forward = keytrack.NewKey("forward", function(dt)
        return input.getRangeActionValue("MoveForward")
    end),
    backward = keytrack.NewKey("backward", function(dt)
        return input.getRangeActionValue("MoveBackward")
    end),
    left = keytrack.NewKey("left", function(dt)
        return input.getRangeActionValue("MoveLeft")
    end),
    right = keytrack.NewKey("right", function(dt)
        return input.getRangeActionValue("MoveRight")
    end),
    jump = keytrack.NewKey("jump", function(dt)
        return input.getRangeActionValue("MoveRight")
    end),
}

local function onFrame(dt)
    if settings.admin.disable then
        return
    end

    if settings.gameplay.animation then
        -- track movement for animation overrides
        for _, k in pairs(keys) do
            k:update(dt)
        end
        --- TODO: override run animation with the Urge
    end
end

return {
    eventHandlers = {
        UiModeChanged = UiModeChanged,
    },
    engineHandlers = {
        onConsume = onConsume,
        onFrame = onFrame,
        onInit = onInit,
        onLoad = onLoad,
        onSave = onSave,
    },
}
