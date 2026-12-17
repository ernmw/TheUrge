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
local interfaces = require("openmw.interfaces")
local util       = require("openmw.util")
local const      = require("scripts.TheUrge.const")
local settings   = require("scripts.TheUrge.settings.settings")
local core              = require("openmw.core")
local MOD_NAME   = require("scripts.TheUrge.ns")
local localization = core.l10n(MOD_NAME)
local SW           = interfaces.StatsWindow
local URGE = interfaces[MOD_NAME]

-- quit early if no SW
if (not SW) or (not settings.gameplay.statswindowextender) or (not URGE) then
    settings.debugPrint("No Stats Window Extender integation. SW="..tostring(SW ~= nil)..", setting="..tostring(settings.gameplay.statswindowextender)..", URGE="..tostring(URGE ~= nil))
    return {}
end

-- IDs defined by Sun's Dusk and Survival Mode for their needs bars
local SUNS_DUSK_SECTION = "sunsDuskStats"
local SURVIVAL_SECTION = "SurvivalNeedsNeedsSection"

--- might return nil if section not ready yet
local function targetSection()
    if interfaces.SunsDusk then
        return SW.getSection(SUNS_DUSK_SECTION) and SUNS_DUSK_SECTION
    end
    if interfaces.SurvivalNeeds then
        return SW.getSection(SURVIVAL_SECTION) and SURVIVAL_SECTION
    end
    return SW.Constants.DefaultSections.HEALTH_STATS
end

local function placement()
    if interfaces.SunsDusk then
        return SW.getSection(SUNS_DUSK_SECTION) and {
            type = SW.Constants.Placement.AFTER,
            target = 'sunsDuskTemp',
            priority = 1,
        }
    end
    -- SurvivalNeeds can optionall hide entries, so don't bother with Placement for it.
    return nil
end

--- this is in an onUpdate because I want the needs bar to appear alongside other needs mods.
local registered = false
local function onUpdate()
    if registered then
        return
    end
    -- piggyback on other survival mod sections.
    -- we have to wait until they are available, though.
    local section = targetSection()
    if not section then
        -- wait until next time
        return
    end
    registered = true

    local C = SW.Constants
    SW.addLineToSection("TheUrge_fullness", section, {
        label = localization("statsbar_name"),
        labelColor = C.Colors.DEFAULT_LIGHT,
        type = C.LineType.PROGRESS_BAR,
        placement = placement(),
        value = function()
            local fullness = URGE.getStatus().fullness
            return {
                value = fullness,
                maxValue = const.MAX_FULLNESS,
                text = tostring(math.floor(fullness)).."/"..tostring(const.MAX_FULLNESS),
                color = fullness > const.SAFE_FULLNESS and const.DANGER_COLOR or const.SAFE_COLOR,
                textColor = fullness >= const.MAX_FULLNESS and C.Colors.DAMAGED or nil,
                size = util.vector2(130, SW.Templates.STATS.LINE_HEIGHT),
            }
        end,
        tooltip = function()
            return SW.TooltipBuilders.HEADER(localization("statsbar_name"),
                localization("statsbar_description", {safe_fullness=const.SAFE_FULLNESS}))
        end,
        visibleFn = function()
            return not settings.admin.disable
        end,
    })
end

return {
    engineHandlers = {
        onUpdate = onUpdate,
    },
}
