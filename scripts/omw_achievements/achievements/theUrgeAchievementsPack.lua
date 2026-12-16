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
local MOD_NAME              = require("scripts.TheUrge.ns")
local const = require("scripts.TheUrge.const")
local core  = require('openmw.core')
local localization = core.l10n(MOD_NAME)

local globalVarAchievements = {
    {
        type = "global_variable",
        name = localization("theUrgeAchievement_name"),
        description = localization("theUrgeAchievement_description"),
        variable = const.ACCIDENT_GLOBAL,
        value = 1,
        operator = function(self, givenValue)
            return givenValue == self.value
        end,
        enableProgress = false,
        icon = "Icons\\s\\tx_s_full_nobg.dds",
        bgColor = "green",
        id = const.ACCIDENT_GLOBAL,
        hidden = true
    },
}

return globalVarAchievements
