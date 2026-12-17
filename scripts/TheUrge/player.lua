--[[
TheUrge for OpenMW.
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
local settings   = require("scripts.TheUrge.settings.settings")
local gurgle              = require("scripts.TheUrge.gurgle")
local spell        = require("scripts.TheUrge.spell")
local MOD_NAME            = require("scripts.TheUrge.ns")
local input      = require("openmw.input")
local animation = require('openmw.animation')
local interfaces          = require("openmw.interfaces")
local aux_util           = require("openmw_aux.util")
local core                = require("openmw.core")
local localization = core.l10n(MOD_NAME)
local const = require("scripts.TheUrge.const")
local pself      = require("openmw.self")
local util          = require("openmw.util")
local types      = require("openmw.types")
local AnimationController = interfaces.AnimationController

local persist           = {
    fullness = 0,
    cursed = false,
    skibRunning = false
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
    if persist.fullness < const.SAFE_FULLNESS then
        return 0
    end
    return (persist.fullness - const.SAFE_FULLNESS) / (const.MAX_FULLNESS - const.SAFE_FULLNESS)
end

local function getRecord(entity)
    return entity.type.records[entity.recordId]
end

--- addDirt increases "dirtiness" in Sun's Dusk
local function addDirt(amount)
    local sd = interfaces.SunsDusk
    if sd == nil then
        return
    end
    settings.debugPrint("increasing dirt in Sun's Dusk by "..tostring(amount))
    local saveData = sd and sd.getSaveData()
    if not saveData or not saveData.m_clean then return end
    local cleanData = saveData.m_clean
    cleanData.dirt = math.min(1, math.max(0, cleanData.dirt + amount))
    sd.refreshNeeds("clean")
end

local function evacuate(accident)
    settings.debugPrint("evacuated. accident=" .. tostring(accident))
    gurgle.playGurgle(pself)
    persist.fullness = 0
    if accident then
        pself:sendEvent("ShowMessage", { message = localization("accident_message") })
        if interfaces.SunsDusk then
            addDirt(1)
        else
            persist.cursed = true
            spell.applyAccident()
            core.sendGlobalEvent(MOD_NAME .. "onAccident", { applied = true, player = pself })
        end
    end

    spell.applyFullness(persist.fullness)
end

local function cleaned()
    settings.debugPrint("cleaned")
    persist.cursed = false
    spell.removeAccident()
    core.sendGlobalEvent(MOD_NAME .. "onAccident", { applied = false, player=pself})
end

local function modifyFullness(delta)
    local full = persist.fullness > const.SAFE_FULLNESS

    if full and delta > 0 then
        gurgle.playGurgle(pself)
    end

    persist.fullness = math.min(const.MAX_FULLNESS, math.ceil(persist.fullness + delta))

    if persist.fullness > const.SAFE_FULLNESS and not full then
        --- send a message when we transition to unsafe
        pself:sendEvent("ShowMessage", {message = localization("full_message")})
    end

    if full and settings.gameplay.fullaccident > 0 then
        settings.debugPrint("risky consume")
        local chance = settings.gameplay.fullaccident * normalizedUnsafeMagnitude()
        if math.random() < chance then
            evacuate(true)
        end
    end

    spell.applyFullness(persist.fullness)
end

local function onConsume(item)
    if settings.admin.disable then
        return
    end
    local adjustedWeight = 0
    local rec = getRecord(item)
    if types.Potion.objectIsInstance(item) then
        adjustedWeight = util.clamp(rec.weight, 0.75, 1.25) * settings.gameplay.potionpenalty
    elseif types.Ingredient.objectIsInstance(item) then
        adjustedWeight = util.clamp(rec.weight, 0.25, 10) * settings.gameplay.ingredientpenalty
    end

    modifyFullness(adjustedWeight)
end


local jumpGurgleKeys = {["start"] = true, ["stop"] = true}
interfaces.AnimationController.addTextKeyHandler("jump", function(groupname, key)
    if settings.admin.disable or (settings.gameplay.jumpaccident == 0) then
        return
    end
    if groupname == "jump" and jumpGurgleKeys[key] then
        if persist.fullness > const.SAFE_FULLNESS then
            gurgle.playGurgle(pself)
            if key == "stop" then
                local chance = settings.gameplay.jumpaccident * normalizedUnsafeMagnitude()
                settings.debugPrint("risky jump. chance: "..tostring(chance))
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
key    Event
skibUrge    start
skibUrge    stop
skibRun    start
skibRun    loop start
skibRun    loop stop
skibRun    stop
]]

local MOVE_EPSILON = 0.01
local function isMoving()
    return input.getRangeActionValue("MoveForward") > MOVE_EPSILON or
        input.getRangeActionValue("MoveBackward") > MOVE_EPSILON or
        input.getRangeActionValue("MoveLeft") > MOVE_EPSILON or
        input.getRangeActionValue("MoveRight") > MOVE_EPSILON
end

interfaces.AnimationController.addPlayBlendedAnimationHandler(function(groupname, options)
    if groupname == "runforward" then
        settings.debugPrint("playblended runforward")
        if (persist.fullness > const.SAFE_FULLNESS) and (types.Actor.getStance(pself) == types.Actor.STANCE.Nothing) and (not animation.isPlaying(pself, const.SKIB_RUN)) then
            settings.debugPrint("runforward - groupname:" ..
                groupname .. " - options:" .. aux_util.deepToString(options, 3))
            persist.skibRunning = true
            interfaces.AnimationController.playBlendedAnimation(const.SKIB_RUN, {
                priority = animation.PRIORITY.Hit,
                speed = options.speed,
                blendMask = animation.BLEND_MASK.All,
                loops = options.loops,
                startKey = options.startKey,
                stopKey = options.stopKey
            })
        end
    end
end)

local delay = 0
local function onUpdate(dt)
    if not persist.skibRunning then
        return
    end
    delay = delay + dt
    if delay < 0.05 then
        return
    end
    delay = 0
    local emptyHands = (types.Actor.getStance(pself) == types.Actor.STANCE.Nothing)
    if animation.isPlaying(pself, const.SKIB_RUN) and not (emptyHands and isMoving() and not types.Actor.isSwimming(pself) and types.Actor.isOnGround(pself)) then
        persist.skibRunning = false
        settings.debugPrint("cancel skibrun")
        animation.cancel(pself, const.SKIB_RUN)
    end
end

interfaces.AnimationController.addTextKeyHandler("idle", function(groupname, key)
    if settings.admin.disable or (not settings.gameplay.animation) then
        return
    end
    if (groupname == "idle") and (key == "start") then
        settings.debugPrint("idle start")
        if persist.fullness > const.SAFE_FULLNESS and math.random() > 0.9 then
            settings.debugPrint("override idle start")
            gurgle.playGurgle(pself)
            AnimationController.playBlendedAnimation("skibUrge", {
                priority = animation.PRIORITY.Jump,
                speed = 1,
                blendMask = animation.BLEND_MASK.All,
                loops = 1,
            })
        end
    end
end)

interfaces.AnimationController.addTextKeyHandler("knockdown", function(groupname, key)
    if settings.admin.disable then
        return
    end
    if persist.fullness > const.SAFE_FULLNESS then
        settings.debugPrint("knockdown, do evacuate")
        evacuate(true)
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
        onUpdate = onUpdate,
    },
    interfaceName = MOD_NAME,
    interface = {
        modifyFullness = modifyFullness,
        evacuate = evacuate,
        cleaned = cleaned,
        getStatus = function()
            return persist
        end
    }
}
