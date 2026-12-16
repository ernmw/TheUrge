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
local content = require("openmw.content")
local MOD_NAME = require("scripts.TheUrge.ns")
local const = require("scripts.TheUrge.const")
local core = require("openmw.core")
local localization = core.l10n(MOD_NAME)

--- core.magic.SPELL_TYPE.Ability
local ABILITY_TYPE = 1

local function onContentFilesLoaded()
    content.magicEffects.records[const.FULL_EFFECT] = {
        name        = localization(const.FULL_EFFECT.."_name"),
        description = localization(const.FULL_EFFECT.."_description"),
        icon        = "icons/s/tx_s_full.dds",
        baseCost          = 0,
        harmful           = false,
        hasAttribute      = false,
        hasDuration       = false,
        hasMagnitude      = true,
        hasSkill          = false,
        isAppliedOnce     = true,
        onSelf            = true,
        onTarget          = false,
        onTouch           = false,
        school            = "destruction",
        unreflectable = true,
        casterLinked      = false,
        allowsEnchanting = false,
        allowsSpellmaking = false,

    }

    for i = 1, const.MAX_FULLNESS do
        content.spells.records[const.FULL_SPELL .. "_" .. tostring(i)] = {
            name              = localization(const.FULL_SPELL .. "_name"),
            cost              = 0,
            effects           = { {
                id = const.FULL_EFFECT,
                magnitudeMin = i,
                magnitudeMax = i,
            } },
            alwaysSucceedFlag = true,
            isAutoCalc        = false,
            type              = ABILITY_TYPE
        }
    end

    content.spells.records[const.URGE_SPELL] = {
        name    = localization(const.URGE_SPELL.."_name"),
        cost    = 0,
        effects           = {
            {
                id = "drainattribute",
                affectedAttribute = "agility",
                magnitudeMin = 15,
                magnitudeMax = 15,
            },
            {
                id = "drainskill",
                affectedSkill = "speechcraft",
                magnitudeMin = 25,
                magnitudeMax = 25,
            },
            {
                id = "fortifyattribute",
                affectedAttribute = "speed",
                magnitudeMin = 10,
                magnitudeMax = 10,
                }
        },
        alwaysSucceedFlag = true,
        isAutoCalc        = false,
        type              = ABILITY_TYPE
    }

    content.spells.records[const.ACCIDENT_SPELL] = {
        name    = localization(const.ACCIDENT_SPELL.."_name"),
        cost    = 0,
        effects           = {
            {
                id = "drainattribute",
                affectedAttribute = "speed",
                magnitudeMin = 20,
                magnitudeMax = 20,
            },
            {
                id = "drainattribute",
                affectedAttribute = "personality",
                magnitudeMin = 20,
                magnitudeMax = 20,
            },
            {
                id = "drainskill",
                affectedSkill = "sneak",
                magnitudeMin = 75,
                magnitudeMax = 75,
            },
            {
                id = "weaknesstocommondisease",
                magnitudeMin = 85,
                magnitudeMax = 85,
            },
        },
        alwaysSucceedFlag = true,
        isAutoCalc        = false,
        type              = ABILITY_TYPE
    }

end

return {
    engineHandlers = {
        onContentFilesLoaded = onContentFilesLoaded,
    },
}
