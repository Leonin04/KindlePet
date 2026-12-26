local Dispatcher = require("dispatcher")
local InfoMessage = require("ui/widget/infomessage")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local logger = require("logger")

local Engine = require("kindlepet/engine")
local GoalPopup = require("kindlepet/goal_popup")
local I18n = require("kindlepet/i18n")
local PetScreen = require("kindlepet/pet_screen")
local ReadingTracker = require("kindlepet/reading_tracker")
local Storage = require("kindlepet/storage")

local PLUGIN_DIR = (debug.getinfo(1, "S").source:match("^@(.*/)") or "")

local KindlePet = WidgetContainer:extend{
    name = "kindlepet",
    is_doc_only = false,
}

function KindlePet:init()
    self.tracker = ReadingTracker:new()
    self.last_reward_check_ts = 0
    self.doc_active = false
    self._bookshelf_refresh = nil
    self._reading_poll_task = nil

    self.ui.menu:registerToMainMenu(self)
    self:onDispatcherRegisterActions()
    self:registerSimpleUIModule()
    self:registerZenOSModule()
    if UIManager and type(UIManager.nextTick) == "function" then
        UIManager:nextTick(function()
            self:registerSimpleUIModule()
            self:registerZenOSModule()
        end)
    end
end

local function loadOptionalModule(mod_name, rel_path)
    local ok_mod, mod = pcall(require, mod_name)
    if ok_mod and mod then
        return mod
    end
    ok_mod, mod = pcall(dofile, PLUGIN_DIR .. rel_path)
    if ok_mod and mod then
        return mod
    end
    return nil
end

function KindlePet:registerZenOSModule()
    if self._zenos_registered then
        return
    end
    local mod = loadOptionalModule("kindlepet/zenos_module", "kindlepet/zenos_module.lua")
    if mod then
        self._zenos_module = mod
        if type(mod.register) == "function" and mod.register() then
            self._zenos_registered = true
        end
    end
end

function KindlePet:onZenOSReady()
    self:registerZenOSModule()
end
KindlePet.onZenUIReady = KindlePet.onZenOSReady

function KindlePet:registerSimpleUIModule()
    if self._simpleui_registered then
        return
    end
    local ok_reg, Registry = pcall(require, "modules/moduleregistry")
    if not ok_reg or type(Registry) ~= "table" or type(Registry.register) ~= "function" then
        ok_reg, Registry = pcall(require, "desktop_modules/moduleregistry")
    end
    if ok_reg and type(Registry) == "table" and type(Registry.register) == "function" then
        local mod = loadOptionalModule("kindlepet/simpleui_module", "kindlepet/simpleui_module.lua")
        if mod then
            local ok_call = pcall(Registry.register, mod)
            if ok_call then
                self._simpleui_registered = true
            end
        end
    end
end

function KindlePet:registerBookshelfRefresh(fn)
    if type(fn) == "function" then
        self._bookshelf_refresh = fn
    end
end

function KindlePet:notifyBookshelfRefresh()
    if type(self._bookshelf_refresh) == "function" then
        pcall(self._bookshelf_refresh)
    end
    if self._zenos_module and type(self._zenos_module.refreshHome) == "function" then
        pcall(self._zenos_module.refreshHome)
    end
end

function KindlePet:onDispatcherRegisterActions()
    Dispatcher:registerAction("kindlepet_open", {
        category = "none",
        event = "OpenKindlePet",
        title = "KindlePet",
        general = true,
    })
end

function KindlePet:addToMainMenu(menu_items)
    menu_items.kindlepet = {
        text = "KindlePet",
        sorting_hint = "tools",
        keep_menu_open = true,
        callback = function(touchmenu_instance)
            if touchmenu_instance then
                touchmenu_instance:closeMenu()
            end
            self:onOpenKindlePet()
        end,
    }
end

function KindlePet:showReadingToast(message)
    local shown = false
    local ok, Notification = pcall(require, "ui/widget/notification")
    if ok and Notification and Notification.notify then
        local notify_ok = pcall(function()
            Notification:notify(message)
        end)
        shown = notify_ok
    end
    if not shown then
        UIManager:show(InfoMessage:new{
            text = message,
            timeout = 3,
        })
    end
end

function KindlePet:showGoalPopup(state, lang, reward_info, title_key, food_list, toast_key)
    local foods = food_list or reward_info.foods_granted
    local food_str = self:formatFoodList(lang, foods)
    local streak_text = nil
    if not title_key and reward_info.streak_bonus_food and Engine.FOODS[reward_info.streak_bonus_food] then
        streak_text = I18n.t(
            lang,
            "goal_popup_streak",
            reward_info.streak_days,
            I18n.t(lang, Engine.FOODS[reward_info.streak_bonus_food].name_key)
        )
    end
    local title_str = I18n.t(lang, title_key or "goal_popup_title")
    local fallback_toast_key = toast_key or "reading_toast_goal"

    local show_fn = function()
        local ok = pcall(function()
            local popup = GoalPopup:new{
                plugin_dir = PLUGIN_DIR,
                sprite_dir = Engine.getSpriteDir(PLUGIN_DIR, state),
                state = state,
                pet = state.pet,
                title = title_str,
                subtitle = I18n.t(lang, "goal_popup_foods", food_str),
                streak_text = streak_text,
                timeout = 5,
            }
            UIManager:show(popup)
        end)

        if not ok then
            local msg = I18n.t(lang, fallback_toast_key, food_str)
            if streak_text then
                msg = msg .. " (" .. streak_text .. ")"
            end
            self:showReadingToast(msg)
        end
    end

    if UIManager and type(UIManager.nextTick) == "function" then
        UIManager:nextTick(show_fn)
    else
        show_fn()
    end
end

function KindlePet:formatFoodList(lang, food_ids)
    local names = {}
    for _, fid in ipairs(food_ids) do
        local food = Engine.FOODS[fid]
        if food then
            table.insert(names, I18n.t(lang, food.name_key))
        end
    end
    return table.concat(names, ", ")
end

function KindlePet:syncReadingState(delta_seconds, show_toast)
    local now = os.time()
    local state = Storage.load(now)
    local added = ReadingTracker.addFallbackSeconds(state, delta_seconds, now)

    local today_key, yesterday_key = ReadingTracker.getDateKeys(now)
    local today_secs, source = ReadingTracker.getTodaySeconds(state, now)
    local prev_credited = state.reading.last_credited_minutes or 0
    local prev_update_at = (state.pet and state.pet.last_update_at) or now

    local reward_info = Engine.syncReadingAndGrantRewards(state, today_secs, today_key, yesterday_key, now)
    local tick_events = Engine.tick(state, now)

    local needs_save = added
        or reward_info.changed
        or (state.reading.last_credited_minutes ~= prev_credited)
        or tick_events.died
        or (tick_events.evolved_to ~= nil)

    if needs_save then
        Storage.save(state)
        self:notifyBookshelfRefresh()
    end

    if show_toast then
        local lang = I18n.resolveLanguage(state.settings.language)
        if reward_info.egg_just_ready then
            self:showReadingToast(I18n.t(lang, "egg_ready_toast"))
        end
        if reward_info.adoption_ticket_granted then
            self:showReadingToast(I18n.t(lang, "adoption_ticket_toast"))
        end
        if reward_info.goal_just_completed then
            self:showGoalPopup(state, lang, reward_info)
        elseif reward_info.extra_goal_just_completed and #reward_info.extra_foods > 0 then
            self:showGoalPopup(state, lang, reward_info, "extra_popup_title", reward_info.extra_foods, "reading_toast_extra")
        elseif #reward_info.extra_foods > 0 then
            local extra_str = self:formatFoodList(lang, reward_info.extra_foods)
            self:showReadingToast(I18n.t(lang, "reading_toast_extra", extra_str))
        end
    end

    return state, today_secs, source, reward_info, tick_events, prev_update_at
end

function KindlePet:stopReadingPoll()
    if self._reading_poll_task then
        UIManager:unschedule(self._reading_poll_task)
        self._reading_poll_task = nil
    end
end

function KindlePet:scheduleReadingPoll()
    self:stopReadingPoll()
    if not self.doc_active then
        return
    end
    self._reading_poll_task = function()
        self._reading_poll_task = nil
        if not self.doc_active then
            return
        end
        local now = os.time()
        local delta = self.tracker:onActivity(now)
        if (now - self.last_reward_check_ts) >= 55 then
            self.last_reward_check_ts = now
            self:syncReadingState(delta, true)
        elseif delta > 0 then
            local state = Storage.load(now)
            if ReadingTracker.addFallbackSeconds(state, delta, now) then
                Storage.save(state)
            end
        end
        self:scheduleReadingPoll()
    end
    UIManager:scheduleIn(60, self._reading_poll_task)
end

function KindlePet:onReaderReady()
    self.doc_active = true
    self.tracker:onSessionStart(os.time())
    self:scheduleReadingPoll()
end

function KindlePet:onPageUpdate()
    local now = os.time()
    local delta = self.tracker:onActivity(now)
    if (now - self.last_reward_check_ts) >= 60 or delta >= 30 then
        self.last_reward_check_ts = now
        self:syncReadingState(delta, true)
    elseif delta > 0 then
        local state = Storage.load(now)
        if ReadingTracker.addFallbackSeconds(state, delta, now) then
            Storage.save(state)
        end
    end
end

function KindlePet:onSuspend()
    self:stopReadingPoll()
    if self.doc_active then
        local delta = self.tracker:onSessionPause(os.time())
        self:syncReadingState(delta, false)
    end
end
KindlePet.onEnterStandby = KindlePet.onSuspend

function KindlePet:onResume()
    if self.doc_active then
        self.tracker:onSessionStart(os.time())
        self:scheduleReadingPoll()
    end
end
KindlePet.onLeaveStandby = KindlePet.onResume

function KindlePet:onCloseDocument()
    self:stopReadingPoll()
    if self.doc_active then
        self.doc_active = false
        local delta = self.tracker:onSessionPause(os.time())
        self:syncReadingState(delta, false)
    end
end

function KindlePet:onExit()
    self:stopReadingPoll()
end

function KindlePet:onOpenKindlePet()
    local delta = 0
    if self.doc_active then
        delta = self.tracker:onActivity(os.time())
    end

    local state, today_secs, source, reward_info, tick_events, prev_update_at = self:syncReadingState(delta, false)
    Storage.save(state)

    local lang = I18n.resolveLanguage(state.settings.language)
    local initial_caption
    if tick_events.evolved_to then
        local stage_name = I18n.t(lang, Engine.getStageLabelKey(state.pet))
        initial_caption = I18n.t(lang, "status_evolved", state.pet.name, stage_name)
    elseif reward_info.goal_just_completed then
        local msg = I18n.t(lang, "reading_reward_banner", self:formatFoodList(lang, reward_info.foods_granted))
        if reward_info.streak_bonus_food then
            msg = msg .. I18n.t(
                lang,
                "reading_streak_bonus",
                reward_info.streak_days,
                I18n.t(lang, Engine.FOODS[reward_info.streak_bonus_food].name_key)
            )
        end
        if reward_info.adoption_ticket_granted then
            msg = msg .. " " .. I18n.t(lang, "adoption_ticket_banner", state.adoption_tickets or 1)
        end
        initial_caption = msg
    elseif reward_info.adoption_ticket_granted then
        initial_caption = I18n.t(lang, "adoption_ticket_banner", state.adoption_tickets or 1)
    elseif #reward_info.extra_foods > 0 then
        initial_caption = I18n.t(lang, "reading_extra_banner", self:formatFoodList(lang, reward_info.extra_foods))
    elseif state.pet.alive
        and state.pet.stage ~= "egg"
        and Engine.getBaseMood(state.pet) == "happy"
        and (state.pet.poops or 0) < 2
    then
        local now = os.time()
        local absent_hours = (now - (prev_update_at or now)) / 3600
        local hour = tonumber(os.date("%H", now)) or 12
        if absent_hours >= 24 then
            initial_caption = I18n.t(lang, "greet_missed_you", state.pet.name)
        elseif hour >= 22 or hour < 6 then
            initial_caption = I18n.t(lang, "greet_night", state.pet.name)
        elseif hour >= 6 and hour < 12 then
            initial_caption = I18n.t(lang, "greet_morning", state.pet.name)
        end
    end

    local screen = PetScreen:new{
        plugin_dir = PLUGIN_DIR,
        state = state,
        today_seconds = today_secs,
        reading_source = source,
        initial_caption = initial_caption,
        on_state_changed = function()
            self:notifyBookshelfRefresh()
        end,
    }
    UIManager:show(screen)
    UIManager:setDirty(screen, "full")
    if UIManager and type(UIManager.nextTick) == "function" then
        local function afterFarewell()
            if not screen.is_open then
                return
            end
            if state.pending_ticket_popup then
                screen:showTicketEarnedDialog(function()
                    if screen.is_open and Engine.isEggReadyToHatch(screen.state and screen.state.pet) then
                        screen:startHatchFlow()
                    end
                end)
            elseif Engine.isEggReadyToHatch(screen.state and screen.state.pet) then
                screen:startHatchFlow()
            end
        end

        if state.pending_farewell then
            UIManager:nextTick(function()
                if screen.is_open then
                    screen:showFarewellDialog(afterFarewell)
                end
            end)
        elseif state.pending_ticket_popup or Engine.isEggReadyToHatch(state.pet) then
            UIManager:nextTick(afterFarewell)
        end
    end
    return true
end

return KindlePet
