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
local core = require('openmw.core')

local gurgles             = {
    "gurgle_1.mp3", "gurgle_2.mp3", "gurgle_2.mp3", "gurgle_4.mp3", "gurgle_5.mp3", "gurgle_6.mp3", "gurgle_7.mp3", "gurgle_8.mp3"
}

local function getSoundFilePath(file)
    return string.lower("Sound\\" .. MOD_NAME .. "\\" .. file)
end

for i, base in ipairs(gurgles) do
    gurgles[i] = getSoundFilePath(base)
end

local function anyPlaying(actor)
    for _, base in ipairs(gurgles) do
        if core.sound.isSoundFilePlaying(base, actor) then
            return true
        end
    end
end

local function playSound(file, actor)
    if settings.gameplay.volume > 0 then
        if not anyPlaying(actor) then
            settings.debugPrint("play sound "..tostring(file).." vol: "..tostring(settings.gameplay.volume))
            core.sound.playSoundFile3d(file, actor, {
                volume = settings.gameplay.volume,
                pitch = math.random() / 4 + 0.825
            })
        end
    end
end

local function playGurgle(actor)
    playSound(gurgles[math.random(#gurgles)], actor)
end

return {
    playGurgle = playGurgle
}
