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
local core       = require("openmw.core")
local pself      = require("openmw.self")


local gurgles             = {
    "gurgle_1.wav", "gurgle_2.wav", "gurgle_2.wav", "gurgle_4.wav", "gurgle_5.wav", "gurgle_6.wav", "gurgle_7.wav", "gurgle_8.wav"
}

local function getSoundFilePath(file)
    return "Sound\\" .. MOD_NAME .. "\\" .. file
end

for i, base in ipairs(gurgles) do
    gurgles[i] = getSoundFilePath(base)
end

local function playSound(file)
    if settings.gameplay.volume > 0 then
        core.sound.playSoundFile3d(getSoundFilePath(file), pself, {
            volume = settings.gameplay.volume,
        })
    end
end

local function playGurgle()
    playSound(gurgles[math.random(#gurgles)])
end

return {
    playGurgle = playGurgle
}
