local DataStorage = require("datastorage")
local lfs = require("libs/libkoreader-lfs")
local logger = require("logger")

local ReadingTracker = {}
ReadingTracker.__index = ReadingTracker

function ReadingTracker:new()
    local obj = {
        active = false,
        last_tick_ts = nil,
    }
    return setmetatable(obj, self)
end

function ReadingTracker.getDateKeys(now)
    now = now or os.time()
    local t = os.date("*t", now)
    local start_of_today = os.time({
        year = t.year,
        month = t.month,
        day = t.day,
        hour = 0,
        min = 0,
        sec = 0,
        isdst = t.isdst,
    })
    local end_of_today = start_of_today + 86400
    local today_key = os.date("%Y-%m-%d", start_of_today)
    local yesterday_key = os.date("%Y-%m-%d", start_of_today - 43200)
    return today_key, yesterday_key, start_of_today, end_of_today
end

function ReadingTracker:onSessionStart(now)
    now = now or os.time()
    self.active = true
    self.last_tick_ts = now
end

function ReadingTracker:onActivity(now)
    now = now or os.time()
    if not self.active then
        self.active = true
        self.last_tick_ts = now
        return 0
    end
    local prev = self.last_tick_ts or now
    self.last_tick_ts = now
    local delta = now - prev
    if delta < 2 or delta > 300 then
        return 0
    end
    return math.floor(delta)
end

function ReadingTracker:onSessionPause(now)
    local delta = 0
    if self.active then
        delta = self:onActivity(now)
    end
    self.active = false
    self.last_tick_ts = nil
    return delta
end

function ReadingTracker.addFallbackSeconds(state, delta_seconds, now)
    if not delta_seconds or delta_seconds <= 0 then
        return false
    end
    local today_key = ReadingTracker.getDateKeys(now)
    if state.reading.fallback_date ~= today_key then
        state.reading.fallback_date = today_key
        state.reading.fallback_seconds = 0
    end
    state.reading.fallback_seconds = (state.reading.fallback_seconds or 0) + math.floor(delta_seconds)
    return true
end

function ReadingTracker.querySqliteTodaySeconds(now)
    local db_path = DataStorage:getSettingsDir() .. "/statistics.sqlite3"
    if lfs.attributes(db_path, "mode") ~= "file" then
        return nil, false
    end

    local _, _, start_of_today, end_of_today = ReadingTracker.getDateKeys(now)

    local ok, secs = pcall(function()
        local SQ3 = require("lua-ljsqlite3/init")
        local conn
        local open_ok, opened = pcall(SQ3.open, db_path, "ro")
        if open_ok and opened then
            conn = opened
        else
            conn = SQ3.open(db_path)
        end
        if not conn then
            return nil
        end

        local function closeAll(stmt)
            if stmt then
                pcall(function() stmt:close() end)
            end
            pcall(function() conn:close() end)
        end

        -- Detect whether page_stat_data (modern) or page_stat (legacy) exists
        local table_name
        local check_stmt = conn:prepare(
            "SELECT name FROM sqlite_master WHERE type IN ('table','view') AND name IN ('page_stat_data','page_stat')"
        )
        if check_stmt then
            local row = check_stmt:step()
            while row do
                if row[1] == "page_stat_data" then
                    table_name = "page_stat_data"
                    break
                elseif row[1] == "page_stat" then
                    table_name = "page_stat"
                end
                row = check_stmt:step()
            end
            pcall(function() check_stmt:close() end)
        end

        if not table_name then
            closeAll(nil)
            return nil
        end

        local query = string.format(
            "SELECT COALESCE(SUM(duration), 0) FROM %s WHERE start_time >= ? AND start_time < ?",
            table_name
        )
        local stmt = conn:prepare(query)
        if not stmt then
            closeAll(nil)
            return nil
        end

        stmt:bind(start_of_today, end_of_today)
        local row = stmt:step()
        local total = 0
        if row and row[1] ~= nil then
            total = tonumber(row[1]) or 0
        end
        closeAll(stmt)
        return math.max(0, math.floor(total))
    end)

    if ok and secs ~= nil then
        return secs, true
    end
    if not ok then
        logger.dbg("KindlePet: statistics.sqlite3 read skipped:", secs)
    end
    return nil, false
end

function ReadingTracker.getTodaySeconds(state, now)
    now = now or os.time()
    local today_key = ReadingTracker.getDateKeys(now)
    local fallback = 0
    if state.reading and state.reading.fallback_date == today_key then
        fallback = state.reading.fallback_seconds or 0
    end

    local sqlite_secs, sqlite_ok = ReadingTracker.querySqliteTodaySeconds(now)
    if sqlite_ok and sqlite_secs ~= nil then
        if sqlite_secs >= fallback then
            return sqlite_secs, "statistics"
        else
            return fallback, "session"
        end
    end
    return fallback, "session"
end

return ReadingTracker
