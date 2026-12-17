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
local util    = require("openmw.util")
return {
    FULL_EFFECT = "sn_full_effect",
    FULL_SPELL    = "sn_full_spell",
    URGE_SPELL    = "sn_urge_spell",
    ACCIDENT_SPELL = "sn_accident_spell",
    SAFE_FULLNESS = 50,
    MAX_FULLNESS        = 100,
    SKIB_RUN       = "skibrun",
    ACCIDENT_GLOBAL = "sn_accident",
    SAFE_COLOR   = util.color.rgb(0.66, 0.63, 0.58),
    DANGER_COLOR = util.color.rgb(0.92, 0.33, 0.10)
}
