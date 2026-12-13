local DataStorage = require("datastorage")
local LuaSettings = require("luasettings")
local Engine = require("kindlepet/engine")

local Storage = {}

local function getSettingsPath()
    return DataStorage:getSettingsDir() .. "/kindlepet.lua"
end

function Storage.load(now)
    local settings = LuaSettings:open(getSettingsPath())
    local raw = settings:readSetting("state")
    return Engine.normalizeState(raw, now or os.time())
end

function Storage.save(state)
    local settings = LuaSettings:open(getSettingsPath())
    settings:saveSetting("state", state)
    settings:flush()
end

return Storage
