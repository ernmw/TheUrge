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
local world                  = require("openmw.world")
local MOD_NAME               = require("scripts.SkibidiNeeds.ns")
local interfaces = require("openmw.interfaces")
local const = require("scripts.SkibidiNeeds.const")


local function onAccident(data)
    settings.debugPrint("handling accident apply: " .. tostring(data.applied))
    local vars = world.mwscript.getGlobalVariables(data.player)
    if data.applied then
        vars[const.ACCIDENT_GLOBAL] = 1
    else
        vars[const.ACCIDENT_GLOBAL] = 0
    end
end

return {
    eventHandlers = {
        [MOD_NAME .. "onAccident"] = onAccident,
    },
}
