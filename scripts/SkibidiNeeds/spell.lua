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
local MOD_NAME   = require("scripts.SkibidiNeeds.ns")
local core             = require("openmw.core")
local const = require("scripts.SkibidiNeeds.const")
local types    = require("openmw.types")
local pself    = require("openmw.self")
local aux_util           = require("openmw_aux.util")

local lastAppliedLevel = -1
local function applyFullness(level)
    level = math.floor(level)
    -- ignore no-ops
    if lastAppliedLevel == level then
        return
    end
    lastAppliedLevel = level

    -- remove previous abilities
    for _, spell in pairs(types.Actor.spells(pself)) do
        if spell.id:sub(1, #const.FULL_SPELL) == const.FULL_SPELL then
            types.Actor.spells(pself):remove(spell.id)
        end
        if level <= const.SAFE_FULLNESS and spell.id == const.URGE_SPELL then
            types.Actor.spells(pself):remove(spell.id)
        end
    end

    if level < 1 then
        --- quit
        return
    end

    if level > const.MAX_FULLNESS then
        error("wrong fullness level: " .. tostring(level))
        return
    end

    --- this is just an indicator for the player, really.
    types.Actor.spells(pself):add(const.FULL_SPELL.."_"..tostring(level))

    --- apply the Urge
    if level > const.SAFE_FULLNESS then
        types.Actor.spells(pself):add(const.URGE_SPELL)
    end
end

local function applyAccident()
    for _, spell in pairs(types.Actor.spells(pself)) do
        if spell.id == const.ACCIDENT_SPELL then
            return
        end
    end
    types.Actor.spells(pself):add(const.ACCIDENT_SPELL)
end

local function removeAccident()
    types.Actor.spells(pself):remove(const.ACCIDENT_SPELL)
end

return {
    applyFullness = applyFullness,
    applyAccident = applyAccident,
    removeAccident = removeAccident,
}
