local Blitbuffer = require("ffi/blitbuffer")
local Button = require("ui/widget/button")
local CenterContainer = require("ui/widget/container/centercontainer")
local Device = require("device")
local FrameContainer = require("ui/widget/container/framecontainer")
local Font = require("ui/font")
local Geom = require("ui/geometry")
local GestureRange = require("ui/gesturerange")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local HorizontalSpan = require("ui/widget/horizontalspan")
local ImageWidget = require("ui/widget/imagewidget")
local InputContainer = require("ui/widget/container/inputcontainer")
local LeftContainer = require("ui/widget/container/leftcontainer")
local LineWidget = require("ui/widget/linewidget")
local ProgressWidget = require("ui/widget/progresswidget")
local RightContainer = require("ui/widget/container/rightcontainer")
local Size = require("ui/size")
local TextBoxWidget = require("ui/widget/textboxwidget")
local TextWidget = require("ui/widget/textwidget")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Screen = Device.screen

local BestiaryDialog = require("kindlepet/bestiary_dialog")
local ConfirmDialog = require("kindlepet/confirm_dialog")
local Engine = require("kindlepet/engine")
local EvolutionDialog = require("kindlepet/evolution_dialog")
local FeedDialog = require("kindlepet/feed_dialog")
local I18n = require("kindlepet/i18n")
local MinigameDialog = require("kindlepet/minigame_dialog")
local MoodMenuDialog = require("kindlepet/mood_menu_dialog")
local PetAnimator = require("kindlepet/pet_animator")
local ReadingTracker = require("kindlepet/reading_tracker")
local RpsDialog = require("kindlepet/rps_dialog")
local SettingsDialogs = require("kindlepet/settings_dialogs")
local SpeciesPickerDialog = require("kindlepet/species_picker_dialog")
local Storage = require("kindlepet/storage")
local UIHelpers = require("kindlepet/ui_helpers")

local PetScreen = InputContainer:extend{
    name = "kindlepet_screen",
    covers_fullscreen = true,
    plugin_dir = "",
    state = nil,
    today_seconds = 0,
    reading_source = "session",
    initial_caption = nil,
    on_state_changed = nil,
    _closing_for_suspend = false,
}

function PetScreen:init()
    self.covers_fullscreen = true
    self.sprite_dir = Engine.getSpriteDir(self.plugin_dir, self.state)
    self.mood_override = nil
    self.caption_override = self.initial_caption
    self.is_open = true
    self.current_frame = nil
    self.tap_targets = {}
    self.animator = PetAnimator:new(self)

    if Device:hasKeys() then
        self.key_events.Close = { { Device.input.group.Back } }
    end
    if Device:isTouchDevice() then
        self.ges_events.Tap = {
            GestureRange:new{
                ges = "tap",
                range = function() return self.dimen end,
            },
        }
    end

    self:buildLayout()
    self:scheduleIdleAfterInitialPaint()
end

function PetScreen:onTap(_, ges)
    if ges and ges.pos and self.tap_targets then
        for _, target in ipairs(self.tap_targets) do
            if UIHelpers.pointInDimen(target.widget and target.widget.dimen, ges.pos) then
                if target.callback then
                    target.callback()
                end
                return true
            end
        end
    end
    -- Swallow taps on empty background so they never leak to the reader/menu underneath
    return true
end

function PetScreen:stopAnimation()
    if self.animator then
        self.animator:stop()
    end
end

function PetScreen:pauseAnimation()
    if self.animator then
        self.animator:pause()
    end
end

function PetScreen:scheduleIdleAfterInitialPaint()
    if self.animator then
        self.animator:scheduleIdleAfterInitialPaint()
    end
end

function PetScreen:resumeAnimation()
    if self.animator then
        self.animator:resume()
    end
end

function PetScreen:playActionAnimation(kind)
    if self.animator then
        self.animator:playAction(kind)
    end
end

function PetScreen:getLang()
    local setting = (self.state and self.state.settings and self.state.settings.language) or "es"
    return I18n.resolveLanguage(setting)
end

function PetScreen:refreshFromDisk(caption_override, mood_override, action_anim_kind)
    self:stopAnimation()
    local now = os.time()
    local state = Storage.load(now)
    local today_key, yesterday_key = ReadingTracker.getDateKeys(now)
    local today_secs, source = ReadingTracker.getTodaySeconds(state, now)
    local reward_info = Engine.syncReadingAndGrantRewards(state, today_secs, today_key, yesterday_key, now)
    local tick_events = Engine.tick(state, now)
    Storage.save(state)

    self.state = state
    self.today_seconds = today_secs
    self.reading_source = source
    self.mood_override = mood_override

    local lang = self:getLang()
    if caption_override then
        self.caption_override = caption_override
    elseif tick_events.evolved_to then
        local stage_name = I18n.t(lang, Engine.getStageLabelKey(state.pet))
        self.caption_override = I18n.t(lang, "status_evolved", state.pet.name, stage_name)
    elseif reward_info.goal_just_completed then
        local names = {}
        for _, fid in ipairs(reward_info.foods_granted) do
            table.insert(names, I18n.t(lang, Engine.FOODS[fid].name_key))
        end
        local msg = I18n.t(lang, "reading_reward_banner", table.concat(names, ", "))
        if reward_info.streak_bonus_food then
            msg = msg .. I18n.t(
                lang,
                "reading_streak_bonus",
                reward_info.streak_days,
                I18n.t(lang, Engine.FOODS[reward_info.streak_bonus_food].name_key)
            )
        end
        self.caption_override = msg
    end

    self:buildLayout()
    UIManager:setDirty(self, "ui")
    if action_anim_kind and state.settings.animations_enabled ~= false and state.pet.alive and state.pet.stage ~= "egg" then
        self:playActionAnimation(action_anim_kind)
    else
        self:resumeAnimation()
    end
end

function PetScreen:mutateAndRefresh(mutator_fn, action_anim_kind, after_refresh_fn)
    self:stopAnimation()
    local now = os.time()
    local state = Storage.load(now)
    local today_key, yesterday_key = ReadingTracker.getDateKeys(now)
    local today_secs, source = ReadingTracker.getTodaySeconds(state, now)
    Engine.syncReadingAndGrantRewards(state, today_secs, today_key, yesterday_key, now)
    local tick_events = Engine.tick(state, now)

    local prev_stage = self.state and self.state.pet and self.state.pet.stage
    local caption, mood, detected_anim = mutator_fn(state, now, today_key, tick_events)
    Storage.save(state)
    if self.on_state_changed then
        pcall(self.on_state_changed)
    end

    self.state = state
    self.today_seconds = today_secs
    self.reading_source = source
    self.mood_override = mood
    self.caption_override = caption
    if self.animator then
        self.animator:reset()
    end

    local refresh_mode = (prev_stage ~= state.pet.stage) and "full" or "ui"
    local anim_to_play = detected_anim or action_anim_kind

    -- Defer widget rebuild past the active button tap callback to avoid freeing the active button mid-tap
    UIManager:nextTick(function()
        if not self.is_open then
            return
        end
        self:buildLayout()
        UIManager:setDirty(self, refresh_mode)
        if after_refresh_fn then
            after_refresh_fn()
        elseif anim_to_play and state.settings.animations_enabled ~= false and state.pet.alive and state.pet.stage ~= "egg" then
            self:playActionAnimation(anim_to_play)
        else
            self:resumeAnimation()
        end
    end)
end

local function formatRemainingHm(secs)
    local total_mins = math.max(1, math.ceil((tonumber(secs) or 0) / 60))
    local hrs = math.floor(total_mins / 60)
    local mins = total_mins % 60
    if hrs > 0 then
        return string.format("%dh %02dm", hrs, mins)
    end
    return string.format("%dm", mins)
end

function PetScreen:getDefaultStatusCaption(lang)
    local pet = self.state.pet
    local t = I18n.t
    local now = os.time()
    if pet.stage == "egg" then
        if Engine.isEggReadyToHatch(pet) then
            return t(lang, "status_egg_ready")
        end
        local rem = math.max(1, Engine.EGG_HATCH_MINUTES - (pet.egg_reading_minutes or 0))
        return t(lang, "status_egg_mission", rem)
    elseif not pet.alive then
        return t(lang, "status_dead", pet.name, Engine.getPetAgeDays(pet, now))
    elseif Engine.isOnVacation(pet, now) then
        local rem_str = formatRemainingHm(Engine.getVacationRemainingSeconds(pet, now))
        return t(lang, "status_vacation", pet.name, rem_str)
    elseif pet.is_sick then
        return t(lang, "status_sick", pet.name)
    elseif pet.hunger < 25 then
        return t(lang, "status_hungry", pet.name)
    elseif pet.poops >= 2 or pet.hygiene < 30 then
        return t(lang, "status_dirty", pet.name)
    elseif pet.happiness < 25 then
        return t(lang, "status_sad", pet.name)
    end
    return t(lang, "status_happy", pet.name)
end

local STATUS_BADGE_HINT_KEYS = {
    ["badge_sick.png"] = "badge_hint_sick",
    ["badge_hungry.png"] = "badge_hint_hungry",
    ["badge_sparkle.png"] = "badge_hint_sparkle",
}

function PetScreen:showCaption(text)
    self.caption_override = text
    UIManager:nextTick(function()
        if not self.is_open then
            return
        end
        self:buildLayout()
        UIManager:setDirty(self, "ui")
        self:resumeAnimation()
    end)
end

function PetScreen:handleBadgeTap(badge_file)
    local hint_key = STATUS_BADGE_HINT_KEYS[badge_file]
    if not hint_key then
        return
    end
    local name = (self.state and self.state.pet and self.state.pet.name) or "Mochi"
    self:showCaption(I18n.t(self:getLang(), hint_key, name))
end

function PetScreen:buildIconTapTarget(sprite_file, icon_size, pad, callback)
    local holder = FrameContainer:new{
        bordersize = 0,
        margin = 0,
        padding = pad or 0,
        background = Blitbuffer.COLOR_WHITE,
        ImageWidget:new{
            file = self.sprite_dir .. sprite_file,
            width = icon_size,
            height = icon_size,
            alpha = true,
        },
    }
    if callback then
        table.insert(self.tap_targets, {
            widget = holder,
            callback = callback,
        })
    end
    return holder
end

function PetScreen:buildStatIcon(kind, value, icon_size, callback)
    local clamped = math.max(0, math.min(100, math.floor((tonumber(value) or 0) + 0.5)))
    local holder = FrameContainer:new{
        bordersize = 0,
        margin = 0,
        padding = Screen:scaleBySize(4),
        background = Blitbuffer.COLOR_WHITE,
        VerticalGroup:new{
            align = "center",
            ImageWidget:new{
                file = string.format("%sstat_%s_%d.png", self.sprite_dir, kind, UIHelpers.statToLevel(value)),
                width = icon_size,
                height = icon_size,
            },
            VerticalSpan:new{ width = Screen:scaleBySize(4) },
            TextWidget:new{
                text = string.format("%d%%", clamped),
                face = Font:getFace("smallinfofont", 16),
                bold = true,
                fgcolor = Blitbuffer.COLOR_BLACK,
                bgcolor = Blitbuffer.COLOR_WHITE,
            },
        },
    }
    if callback then
        table.insert(self.tap_targets, {
            widget = holder,
            callback = callback,
        })
    end
    return holder
end

function PetScreen:buildLayout()
    if self[1] then
        self[1]:free()
    end
    self.tap_targets = {}
    self.sprite_dir = Engine.getSpriteDir(self.plugin_dir, self.state)

    local lang = self:getLang()
    local t = I18n.t
    local pet = self.state.pet
    local now = os.time()

    local sw = Screen:getWidth()
    local sh = Screen:getHeight()
    local pad_h = math.floor(sw * 0.05)
    local content_w = sw - pad_h * 2

    -- 1. Header row
    local stage_str = t(lang, Engine.getStageLabelKey(pet))
    local species_stage_str
    if pet.stage == "egg" then
        species_stage_str = stage_str
    else
        local species_str = t(lang, Engine.getSpeciesLabelKey(pet.species))
        species_stage_str = t(lang, "header_species_stage", species_str, stage_str)
    end
    local age_str
    if pet.stage == "egg" then
        if Engine.isEggReadyToHatch(pet) then
            age_str = t(lang, "egg_ready")
        else
            local egg_min = math.min(Engine.EGG_HATCH_MINUTES, pet.egg_reading_minutes or 0)
            age_str = t(lang, "egg_incubating_sub", egg_min, Engine.EGG_HATCH_MINUTES)
        end
    else
        local days = Engine.getPetAgeDays(pet, now)
        if days == 0 then
            age_str = t(lang, "age_new")
        elseif days == 1 then
            age_str = t(lang, "age_days_one")
        else
            age_str = t(lang, "age_days_many", days)
        end
    end

    local header_icon_size = Screen:scaleBySize(30)
    local header_icon_pad = Screen:scaleBySize(4)
    local header_icon_gap = Screen:scaleBySize(4)
    local btn_vacation = self:buildIconTapTarget("icon_vacation.png", header_icon_size, header_icon_pad, function()
        self:handleVacationTap()
    end)
    local btn_memorial = self:buildIconTapTarget("icon_history.png", header_icon_size, header_icon_pad, function()
        self:showMemorialDialog()
    end)
    local btn_bestiary = self:buildIconTapTarget("icon_bestiary.png", header_icon_size, header_icon_pad, function()
        self:showBestiaryDialog()
    end)
    local btn_settings = self:buildIconTapTarget("icon_settings.png", header_icon_size, header_icon_pad, function()
        self:showSettingsDialog()
    end)
    local btn_close = self:buildIconTapTarget("icon_close.png", header_icon_size, header_icon_pad, function()
        self:closeScreen()
    end)

    local header_btns = HorizontalGroup:new{
        align = "center",
        btn_vacation,
        HorizontalSpan:new{ width = header_icon_gap },
        btn_memorial,
        HorizontalSpan:new{ width = header_icon_gap },
        btn_bestiary,
        HorizontalSpan:new{ width = header_icon_gap },
        btn_settings,
        HorizontalSpan:new{ width = header_icon_gap },
        btn_close,
    }

    local title_w = math.max(100, content_w - header_btns:getSize().w - Size.padding.default)
    local header_title_text = (pet.stage == "egg") and t(lang, "stage_egg") or pet.name
    local header_sub_text = (pet.stage == "egg") and age_str or (species_stage_str .. " • " .. age_str)
    local name_tw = TextWidget:new{
        text = header_title_text,
        face = Font:getFace("tfont", 22),
        bold = true,
        max_width = title_w,
    }
    local sub_tw = TextWidget:new{
        text = header_sub_text,
        face = Font:getFace("smallinfofont", 16),
        max_width = title_w,
    }
    local title_col = VerticalGroup:new{
        align = "left",
        name_tw,
        VerticalSpan:new{ width = Screen:scaleBySize(4) },
        sub_tw,
    }
    local header_h = math.max(title_col:getSize().h, header_btns:getSize().h)
    local title_group = LeftContainer:new{
        dimen = Geom:new{ w = title_w, h = header_h },
        title_col,
    }

    local header_row = HorizontalGroup:new{
        align = "center",
        title_group,
        HorizontalSpan:new{ width = Size.padding.default },
        header_btns,
    }

    local header_divider = LineWidget:new{
        dimen = Geom:new{ w = content_w, h = Size.line.medium },
        background = Blitbuffer.COLOR_BLACK,
    }

    -- 2. Reading progress card (plus extra random challenge bar after completing primary goal)
    local today_min = math.floor(self.today_seconds / 60)
    local goal_min = self.state.settings.daily_goal_minutes or 30
    local streak = (self.state.reading and self.state.reading.streak_days) or 0
    local reading_pct = math.max(0, math.min(1, today_min / math.max(1, goal_min)))
    local reading_label_text
    if today_min >= goal_min then
        reading_label_text = t(lang, "reading_goal_done", today_min, goal_min, streak)
    else
        reading_label_text = t(lang, "reading_progress", today_min, goal_min, streak)
    end

    local card_inner_w = content_w - Size.padding.default * 2 - Size.border.thin * 2
    local reading_col = VerticalGroup:new{
        align = "left",
        TextWidget:new{
            text = reading_label_text,
            face = Font:getFace("smallinfofont"),
            bold = true,
            max_width = card_inner_w,
        },
        VerticalSpan:new{ width = Size.padding.tiny },
        ProgressWidget:new{
            width = card_inner_w,
            height = Screen:scaleBySize(10),
            percentage = reading_pct,
            margin_h = 0,
            margin_v = 0,
            bordersize = Size.border.thin,
            bordercolor = Blitbuffer.COLOR_BLACK,
            bgcolor = Blitbuffer.COLOR_WHITE,
            fillcolor = Blitbuffer.COLOR_BLACK,
        },
    }

    local today_key = ReadingTracker.getDateKeys(now)
    local reading_state = self.state.reading or {}
    local goal_done_today = (reading_state.goal_claimed_date == today_key) or (today_min >= goal_min)
    if goal_done_today then
        local extra_goal_min = tonumber(reading_state.extra_goal_minutes) or 0
        if extra_goal_min <= 0 then
            extra_goal_min = 20
        end
        local extra_min = math.max(0, today_min - goal_min)
        local extra_done = (reading_state.extra_goal_claimed_date == today_key) or (extra_min >= extra_goal_min)
        local extra_pct = math.max(0, math.min(1, extra_min / extra_goal_min))
        local extra_label = extra_done
            and t(lang, "reading_extra_done", extra_min, extra_goal_min)
            or t(lang, "reading_extra_progress", extra_min, extra_goal_min)
        table.insert(reading_col, VerticalSpan:new{ width = Size.padding.small })
        table.insert(reading_col, TextWidget:new{
            text = extra_label,
            face = Font:getFace("smallinfofont"),
            bold = true,
            max_width = card_inner_w,
        })
        table.insert(reading_col, VerticalSpan:new{ width = Size.padding.tiny })
        table.insert(reading_col, ProgressWidget:new{
            width = card_inner_w,
            height = Screen:scaleBySize(8),
            percentage = extra_pct,
            margin_h = 0,
            margin_v = 0,
            bordersize = Size.border.thin,
            bordercolor = Blitbuffer.COLOR_BLACK,
            bgcolor = Blitbuffer.COLOR_WHITE,
            fillcolor = Blitbuffer.COLOR_BLACK,
        })
    end

    local reading_card = FrameContainer:new{
        width = content_w,
        background = Blitbuffer.COLOR_WHITE,
        bordersize = Size.border.thin,
        radius = Size.radius.default,
        padding = Size.padding.default,
        reading_col,
    }

    -- 3. Pet Stage Viewport (clean bordered box with bigger pet)
    local sprite_size = math.floor(math.min(sw * 0.56, sh * 0.34))
    local badge_size = Screen:scaleBySize(34)
    local poop_size = Screen:scaleBySize(34)

    local badge_file = Engine.getStatusBadge(pet)
    local badge_row_w = content_w - Size.padding.default * 2 - Size.border.window * 2
    local badge_widget
    if badge_file then
        badge_widget = self:buildIconTapTarget(badge_file, badge_size, 0, function()
            self:handleBadgeTap(badge_file)
        end)
    else
        badge_widget = VerticalSpan:new{ width = badge_size }
    end
    local evo_widget
    if pet.alive and pet.stage ~= "egg" then
        evo_widget = self:buildIconTapTarget("icon_evolution.png", badge_size, 0, function()
            self:showEvolutionDialog()
        end)
    else
        evo_widget = VerticalSpan:new{ width = badge_size }
    end
    local half_badge_w = math.floor(badge_row_w / 2)
    local top_badge_row = HorizontalGroup:new{
        align = "center",
        LeftContainer:new{
            dimen = Geom:new{ w = half_badge_w, h = badge_size },
            evo_widget,
        },
        RightContainer:new{
            dimen = Geom:new{ w = badge_row_w - half_badge_w, h = badge_size },
            badge_widget,
        },
    }

    local initial_frame = self.mood_override
    if not initial_frame then
        if not pet.alive then
            initial_frame = "dead"
        elseif pet.stage == "egg" then
            initial_frame = "egg"
        else
            initial_frame = Engine.getBaseMood(pet)
        end
    end
    self.sprite_size = sprite_size
    self.current_frame = initial_frame
    local sprite_widget = ImageWidget:new{
        file = self.sprite_dir .. Engine.getSpriteName(pet, self.mood_override),
        width = sprite_size,
        height = sprite_size,
    }
    self.pet_sprite_holder = FrameContainer:new{
        width = sprite_size,
        height = sprite_size,
        bordersize = 0,
        margin = 0,
        padding = 0,
        background = Blitbuffer.COLOR_WHITE,
        sprite_widget,
    }
    if pet.stage == "egg" then
        if Engine.isEggReadyToHatch(pet) then
            table.insert(self.tap_targets, {
                widget = self.pet_sprite_holder,
                callback = function()
                    self:startHatchFlow()
                end,
            })
        end
    elseif pet.alive then
        table.insert(self.tap_targets, {
            widget = self.pet_sprite_holder,
            callback = function()
                self:handlePet()
            end,
        })
    end

    local pet_top_nudge = (pet.stage == "egg" or not pet.alive) and 0 or math.floor(sprite_size * 0.08)

    local poop_row
    if pet.alive and pet.stage ~= "egg" and (pet.poops or 0) > 0 then
        local poop_group = HorizontalGroup:new{ align = "center" }
        for i = 1, pet.poops do
            if i > 1 then
                table.insert(poop_group, HorizontalSpan:new{ width = Size.padding.default })
            end
            table.insert(poop_group, ImageWidget:new{
                file = self.sprite_dir .. "poop.png",
                width = poop_size,
                height = poop_size,
            })
        end
        poop_row = poop_group
    else
        poop_row = VerticalSpan:new{ width = math.max(Size.padding.small, poop_size - pet_top_nudge) }
    end

    local caption_text = self.caption_override or self:getDefaultStatusCaption(lang)
    local caption_widget = TextBoxWidget:new{
        text = caption_text,
        face = Font:getFace("cfont", 17),
        width = content_w,
        alignment = "center",
    }

    local stage_inner_box = FrameContainer:new{
        width = content_w,
        background = Blitbuffer.COLOR_WHITE,
        bordersize = UIHelpers.STYLE.window_border,
        radius = UIHelpers.STYLE.window_radius,
        padding = Size.padding.default,
        VerticalGroup:new{
            align = "center",
            top_badge_row,
            VerticalSpan:new{ width = Size.padding.small + pet_top_nudge },
            CenterContainer:new{
                dimen = Geom:new{ w = badge_row_w, h = sprite_size },
                self.pet_sprite_holder,
            },
            VerticalSpan:new{ width = Size.padding.small },
            poop_row,
        },
    }
    self.stage_inner_box = stage_inner_box

    local stage_frame = VerticalGroup:new{
        align = "center",
        stage_inner_box,
        VerticalSpan:new{ width = Size.padding.small },
        caption_widget,
    }

    -- 4. Stat circles (hidden during egg stage; hunger = feed, hygiene = clean, happiness = mood menu)
    local stats_group = nil
    if pet.stage ~= "egg" then
        local icon_size = math.max(Screen:scaleBySize(78), math.floor(math.min(sw * 0.24, sh * 0.14)))
        local icon_gap = math.floor(icon_size * 0.26)
        local can_care = pet.alive
        local stats_row = HorizontalGroup:new{
            align = "center",
            self:buildStatIcon("hunger", pet.hunger, icon_size, can_care and function()
                self:showFeedDialog()
            end or nil),
            HorizontalSpan:new{ width = icon_gap },
            self:buildStatIcon("hygiene", pet.hygiene, icon_size, can_care and function()
                self:handleClean()
            end or nil),
            HorizontalSpan:new{ width = icon_gap },
            self:buildStatIcon("happiness", pet.happiness, icon_size, can_care and function()
                self:showMoodMenu()
            end or nil),
        }
        stats_group = CenterContainer:new{
            dimen = Geom:new{ w = content_w, h = stats_row:getSize().h },
            stats_row,
        }
    end

    -- 5. Action Buttons / Egg Mission (egg shows 15-min incubation progress; dead pet shows memorial/new egg)
    local btn_gap = Size.padding.default
    local half_btn_w = math.floor((content_w - btn_gap) / 2)
    local action_group = nil
    if pet.stage == "egg" then
        local egg_goal = math.max(1, Engine.EGG_HATCH_MINUTES)
        local egg_min = math.min(egg_goal, pet.egg_reading_minutes or 0)
        local egg_ready = Engine.isEggReadyToHatch(pet)
        local mission_label = egg_ready
            and t(lang, "egg_mission_done", egg_min, egg_goal)
            or t(lang, "egg_mission_progress", egg_min, egg_goal)
        local mission_pct = math.max(0, math.min(1, egg_min / egg_goal))
        action_group = FrameContainer:new{
            width = content_w,
            background = Blitbuffer.COLOR_WHITE,
            bordersize = Size.border.thin,
            radius = Size.radius.default,
            padding = Size.padding.default,
            VerticalGroup:new{
                align = "left",
                TextWidget:new{
                    text = mission_label,
                    face = Font:getFace("smallinfofont"),
                    bold = true,
                    max_width = card_inner_w,
                },
                VerticalSpan:new{ width = Size.padding.tiny },
                ProgressWidget:new{
                    width = card_inner_w,
                    height = Screen:scaleBySize(10),
                    percentage = mission_pct,
                    margin_h = 0,
                    margin_v = 0,
                    bordersize = Size.border.thin,
                    bordercolor = Blitbuffer.COLOR_BLACK,
                    bgcolor = Blitbuffer.COLOR_WHITE,
                    fillcolor = Blitbuffer.COLOR_BLACK,
                },
            },
        }
    elseif not pet.alive then
        action_group = HorizontalGroup:new{
            align = "center",
            Button:new{
                text = t(lang, "btn_new_egg"),
                width = half_btn_w,
                bordersize = UIHelpers.STYLE.card_border,
                radius = UIHelpers.STYLE.card_radius,
                padding_v = Size.padding.large,
                text_font_size = 18,
                show_parent = self,
                callback = function()
                    self:startNewEggFlow()
                end,
            },
            HorizontalSpan:new{ width = btn_gap },
            Button:new{
                text = t(lang, "btn_view_memorial"),
                width = half_btn_w,
                bordersize = UIHelpers.STYLE.card_border,
                radius = UIHelpers.STYLE.card_radius,
                padding_v = Size.padding.large,
                text_font_size = 18,
                show_parent = self,
                callback = function()
                    self:showMemorialDialog()
                end,
            },
        }
    end

    -- Compute flexible vertical gaps so the layout fills the full screen height cleanly
    local top_pad = Size.padding.large
    local bottom_pad = Size.padding.large
    local stats_h = stats_group and stats_group:getSize().h or 0
    local action_h = action_group and action_group:getSize().h or 0
    local fixed_h = top_pad
        + header_row:getSize().h
        + Size.padding.small
        + header_divider:getSize().h
        + Size.padding.default
        + reading_card:getSize().h
        + stage_frame:getSize().h
        + stats_h
        + action_h
        + bottom_pad
    local remaining_h = math.max(Size.padding.default * 3, sh - fixed_h)
    local gap1, gap2, gap3
    if stats_group and action_group then
        gap1 = math.floor(remaining_h * 0.25)
        gap2 = math.floor(remaining_h * 0.35)
        gap3 = math.max(Size.padding.default, remaining_h - gap1 - gap2)
    elseif stats_group then
        gap1 = math.floor(remaining_h * 0.32)
        gap2 = math.floor(remaining_h * 0.36)
        gap3 = math.max(Size.padding.default, remaining_h - gap1 - gap2)
    else
        gap1 = math.floor(remaining_h * 0.45)
        gap2 = math.max(Size.padding.default, remaining_h - gap1)
        gap3 = 0
    end

    local main_column = VerticalGroup:new{
        align = "center",
        VerticalSpan:new{ width = top_pad },
        header_row,
        VerticalSpan:new{ width = Size.padding.small },
        header_divider,
        VerticalSpan:new{ width = Size.padding.default },
        reading_card,
        VerticalSpan:new{ width = gap1 },
        stage_frame,
        VerticalSpan:new{ width = gap2 },
    }
    if stats_group then
        table.insert(main_column, stats_group)
        table.insert(main_column, VerticalSpan:new{ width = gap3 })
    end
    if action_group then
        table.insert(main_column, action_group)
    end
    table.insert(main_column, VerticalSpan:new{ width = bottom_pad })

    self[1] = FrameContainer:new{
        width = sw,
        height = sh,
        background = Blitbuffer.COLOR_WHITE,
        bordersize = 0,
        margin = 0,
        padding_top = 0,
        padding_bottom = 0,
        padding_left = pad_h,
        padding_right = pad_h,
        main_column,
    }
    self.dimen = Geom:new{ x = 0, y = 0, w = sw, h = sh }
end

function PetScreen:handleClean()
    local lang = self:getLang()
    self:mutateAndRefresh(function(state, now)
        local res = Engine.clean(state, now)
        if res.ok then
            return I18n.t(lang, "msg_cleaned", res.hygiene_gain), "happy_talk", "joy"
        elseif res.reason == "already_clean" then
            return I18n.t(lang, "msg_already_clean", state.pet.name), nil, nil
        end
        return nil, nil, nil
    end)
end

function PetScreen:handlePet()
    local lang = self:getLang()
    self:mutateAndRefresh(function(state, now)
        local res = Engine.pet(state, now)
        if res.ok then
            return I18n.t(lang, "msg_petted", state.pet.name, res.happiness_gain), "happy_talk", "joy"
        elseif res.reason == "cooldown" then
            return I18n.t(lang, "msg_pet_cooldown", res.remaining_min), nil, nil
        end
        return nil, nil, nil
    end)
end

function PetScreen:handleVacationTap()
    self:pauseAnimation()
    local lang = self:getLang()
    local t = I18n.t
    local pet = self.state and self.state.pet
    local now = os.time()
    if not pet or not pet.alive or pet.stage == "egg" then
        UIManager:show(ConfirmDialog:new{
            title = t(lang, "vacation_title"),
            text = t(lang, "vacation_unavailable"),
            ok_text = t(lang, "btn_ok"),
            cancel_text = nil,
            single_button = true,
            icon_file = self.sprite_dir .. "icon_vacation.png",
            target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
            ok_callback = function()
                if self.is_open then
                    self:resumeAnimation()
                end
            end,
        })
        return
    end
    if Engine.isOnVacation(pet, now) then
        local rem_str = formatRemainingHm(Engine.getVacationRemainingSeconds(pet, now))
        UIManager:show(ConfirmDialog:new{
            title = t(lang, "vacation_title"),
            text = t(lang, "vacation_confirm_end", rem_str),
            ok_text = t(lang, "btn_ok"),
            cancel_text = t(lang, "btn_cancel"),
            target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
            ok_callback = function()
                self:mutateAndRefresh(function(state, cur_now)
                    local res = Engine.endVacation(state, cur_now)
                    if res.ok then
                        return t(lang, "msg_vacation_ended", state.pet.name), "happy_talk", "joy"
                    end
                    return nil, nil, nil
                end)
            end,
            cancel_callback = function()
                if self.is_open then
                    self:resumeAnimation()
                end
            end,
        })
    else
        UIManager:show(ConfirmDialog:new{
            title = t(lang, "vacation_title"),
            text = t(lang, "vacation_confirm_start"),
            ok_text = t(lang, "btn_ok"),
            cancel_text = t(lang, "btn_cancel"),
            target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
            ok_callback = function()
                self:mutateAndRefresh(function(state, cur_now)
                    local res = Engine.startVacation(state, cur_now)
                    if res.ok then
                        return t(lang, "msg_vacation_started", state.pet.name), nil, nil
                    end
                    return nil, nil, nil
                end)
            end,
            cancel_callback = function()
                if self.is_open then
                    self:resumeAnimation()
                end
            end,
        })
    end
end

function PetScreen:showFeedDialog()
    self:pauseAnimation()
    local lang = self:getLang()
    local dlg = FeedDialog:new{
        plugin_dir = self.plugin_dir,
        sprite_dir = self.sprite_dir,
        state = self.state,
        lang = lang,
        target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
        on_select = function(fid)
            self:mutateAndRefresh(function(state, now)
                local today_key, yesterday_key = ReadingTracker.getDateKeys(now)
                local res = Engine.feed(state, fid, now, today_key, yesterday_key)
                if res.ok then
                    if res.streak_restored then
                        return I18n.t(lang, "msg_streak_restored", res.streak_restored), "happy_talk", "joy"
                    end
                    local fname = I18n.t(lang, res.food.name_key)
                    return I18n.t(lang, "msg_fed", state.pet.name, fname, res.food.hunger, res.food.happiness), "eat", "eat"
                elseif res.reason == "no_lost_streak" then
                    return I18n.t(lang, "msg_no_lost_streak"), nil, nil
                end
                return nil, nil, nil
            end)
        end,
        on_cancel = function()
            self:resumeAnimation()
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

function PetScreen:recordMinigameOutcome(won, lang, game_id)
    local now = os.time()
    local state = Storage.load(now)
    local today_key, yesterday_key = ReadingTracker.getDateKeys(now)
    local today_secs = ReadingTracker.getTodaySeconds(state, now)
    Engine.syncReadingAndGrantRewards(state, today_secs, today_key, yesterday_key, now)
    local res = Engine.applyMinigameResult(state, won, today_key, now, game_id)
    Storage.save(state)
    if res.ok then
        if not res.rewarded then
            return I18n.t(lang, "msg_game_cap")
        elseif res.won then
            return I18n.t(lang, "msg_game_won", res.happiness_gain)
        else
            return I18n.t(lang, "msg_game_lost", res.happiness_gain)
        end
    end
    return nil
end

function PetScreen:showMoodMenu()
    self:pauseAnimation()
    local lang = self:getLang()
    local dlg = MoodMenuDialog:new{
        plugin_dir = self.plugin_dir,
        sprite_dir = self.sprite_dir,
        state = self.state,
        lang = lang,
        target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
        on_select = function(action_id)
            if action_id == "cups" then
                self:openMinigame()
            elseif action_id == "rps" then
                self:openRpsMinigame()
            elseif action_id == "pet" then
                self:handlePet()
            else
                self:resumeAnimation()
            end
        end,
        on_cancel = function()
            self:resumeAnimation()
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

function PetScreen:openMinigame()
    self:pauseAnimation()
    local lang = self:getLang()
    local pet = self.state.pet
    local completed_won = nil
    local last_caption = nil
    local dlg = MinigameDialog:new{
        lang = lang,
        pet_name = pet.name,
        sprite_dir = self.sprite_dir,
        pet_sprite = Engine.getSpriteName(pet, "happy"),
        pet_sprite_talk = Engine.getSpriteName(pet, "happy_talk"),
        target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
        on_round_complete = function(won)
            completed_won = won
            last_caption = self:recordMinigameOutcome(won, lang, "cups")
        end,
        on_close_callback = function()
            if not self.is_open then
                return
            end
            if completed_won ~= nil then
                self:refreshFromDisk(last_caption, "happy_talk", "joy")
            else
                UIManager:setDirty(self, "ui")
                self:resumeAnimation()
            end
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

function PetScreen:openRpsMinigame()
    self:pauseAnimation()
    local lang = self:getLang()
    local pet = self.state.pet
    local completed_won = nil
    local last_caption = nil
    local dlg = RpsDialog:new{
        lang = lang,
        pet_name = pet.name,
        plugin_dir = self.plugin_dir,
        sprite_dir = self.sprite_dir,
        state = self.state,
        pet_sprite = Engine.getSpriteName(pet, "happy"),
        pet_sprite_talk = Engine.getSpriteName(pet, "happy_talk"),
        target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
        on_round_complete = function(won)
            completed_won = won
            last_caption = self:recordMinigameOutcome(won, lang, "rps")
        end,
        on_close_callback = function()
            if not self.is_open then
                return
            end
            if completed_won ~= nil then
                self:refreshFromDisk(last_caption, "happy_talk", "joy")
            else
                UIManager:setDirty(self, "ui")
                self:resumeAnimation()
            end
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

function PetScreen:showNameDialog(is_hatching, chosen_species)
    SettingsDialogs.showNameDialog(self, is_hatching, chosen_species)
end

function PetScreen:showFarewellDialog(on_done)
    local fw = self.state and self.state.pending_farewell
    if not fw then
        if on_done then
            on_done()
        end
        return
    end
    self.state.pending_farewell = nil
    Storage.save(self.state)
    self:pauseAnimation()
    local lang = self:getLang()
    local t = I18n.t
    local food_names = {}
    for _, fid in ipairs(fw.bonus_foods or {}) do
        local f = Engine.FOODS[fid]
        if f then
            table.insert(food_names, t(lang, f.name_key))
        end
    end
    local foods_str = table.concat(food_names, ", ")
    local body = t(lang, "farewell_body", fw.name or "Mochi", fw.age_days or 21, fw.reading_minutes or 0, foods_str)
    if fw.perfect_care then
        body = body .. "\n\n" .. t(lang, "farewell_perfect_bonus")
    end
    local sp_file = "icon_crown.png"
    if fw.species then
        sp_file = Engine.getSpriteName({
            alive = true,
            species = fw.species,
            stage = fw.stage or "adult",
        }, "happy")
    end
    UIManager:show(ConfirmDialog:new{
        title = t(lang, "farewell_title"),
        text = body,
        ok_text = t(lang, "btn_ok"),
        cancel_text = nil,
        single_button = true,
        icon_file = self.sprite_dir .. sp_file,
        target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
        ok_callback = function()
            if self.is_open then
                self:resumeAnimation()
            end
            if on_done then
                UIManager:nextTick(on_done)
            end
        end,
    })
end

function PetScreen:showTicketEarnedDialog(on_done)
    if self.state then
        self.state.pending_ticket_popup = false
        Storage.save(self.state)
    end
    self:pauseAnimation()
    local lang = self:getLang()
    local t = I18n.t
    local tickets = (self.state and self.state.adoption_tickets) or 1
    UIManager:show(ConfirmDialog:new{
        title = t(lang, "adoption_ticket_title"),
        text = t(lang, "adoption_ticket_earned_msg", tickets),
        ok_text = t(lang, "btn_ok"),
        cancel_text = nil,
        single_button = true,
        icon_file = self.sprite_dir .. "icon_ticket.png",
        target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
        ok_callback = function()
            if self.is_open then
                self:resumeAnimation()
            end
            if on_done then
                UIManager:nextTick(on_done)
            end
        end,
    })
end

function PetScreen:startHatchFlow()
    if not Engine.isEggReadyToHatch(self.state and self.state.pet) then
        return
    end
    local tickets = (self.state and self.state.adoption_tickets) or 0
    if tickets <= 0 then
        self:showNameDialog(true, nil)
        return
    end
    self:pauseAnimation()
    local lang = self:getLang()
    local t = I18n.t
    UIManager:show(ConfirmDialog:new{
        title = t(lang, "adoption_ticket_title"),
        text = t(lang, "adoption_ticket_prompt", tickets),
        ok_text = t(lang, "btn_use_ticket"),
        cancel_text = t(lang, "btn_random_species"),
        target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
        ok_callback = function()
            UIManager:nextTick(function()
                if self.is_open then
                    self:showSpeciesPickerDialog()
                end
            end)
        end,
        cancel_callback = function()
            UIManager:nextTick(function()
                if self.is_open then
                    self:showNameDialog(true, nil)
                end
            end)
        end,
    })
end

function PetScreen:showSpeciesPickerDialog()
    self:pauseAnimation()
    local lang = self:getLang()
    local dlg = SpeciesPickerDialog:new{
        plugin_dir = self.plugin_dir,
        sprite_dir = self.sprite_dir,
        state = self.state,
        lang = lang,
        target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
        on_select = function(species)
            UIManager:nextTick(function()
                if self.is_open then
                    self:showNameDialog(true, species)
                end
            end)
        end,
        on_cancel = function()
            self:resumeAnimation()
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

function PetScreen:startNewEggFlow(is_manual_reset)
    local lang = self:getLang()
    self:mutateAndRefresh(function(state, now)
        Engine.startNewEgg(state, now, true, is_manual_reset == true)
        return I18n.t(lang, "msg_new_egg"), "egg", nil
    end)
end

function PetScreen:showEvolutionDialog()
    local info = Engine.getEvolutionProgress(self.state and self.state.pet, os.time())
    if not info then
        return
    end
    self:pauseAnimation()
    local dlg = EvolutionDialog:new{
        plugin_dir = self.plugin_dir,
        sprite_dir = self.sprite_dir,
        state = self.state,
        info = info,
        lang = self:getLang(),
        target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
        on_close = function()
            if self.is_open then
                self:resumeAnimation()
            end
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

function PetScreen:showBestiaryDialog()
    self:pauseAnimation()
    local dlg = BestiaryDialog:new{
        plugin_dir = self.plugin_dir,
        sprite_dir = self.sprite_dir,
        state = self.state,
        lang = self:getLang(),
        target_dimen = self.stage_inner_box and self.stage_inner_box.dimen,
        on_close = function()
            if self.is_open then
                self:resumeAnimation()
            end
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

function PetScreen:showSettingsDialog()
    SettingsDialogs.showSettings(self)
end

function PetScreen:showInstructionsDialog()
    SettingsDialogs.showInstructionsDialog(self)
end

function PetScreen:showGoalSpinDialog()
    SettingsDialogs.showGoalSpinDialog(self)
end

function PetScreen:showMemorialDialog()
    SettingsDialogs.showMemorialDialog(self)
end

function PetScreen:onSuspend()
    -- Close cleanly before sleeping so home-screen plugins (Bookshelf, etc.)
    -- find the window stack exactly as they left it on wake.
    -- Do NOT return true: the Suspend event must keep propagating.
    if self.is_open then
        self._closing_for_suspend = true
        self.is_open = false
        self:stopAnimation()
        UIManager:close(self)
    end
end
PetScreen.onEnterStandby = PetScreen.onSuspend

function PetScreen:onResume()
    if self.is_open then
        self:resumeAnimation()
    end
end
PetScreen.onLeaveStandby = PetScreen.onResume

function PetScreen:onClose()
    self:closeScreen()
    return true
end

function PetScreen:closeScreen()
    self._closing_for_suspend = false
    self.is_open = false
    self:stopAnimation()
    if self.on_state_changed then
        pcall(self.on_state_changed)
    end
    UIManager:close(self, "full")
end

function PetScreen:onCloseWidget()
    self.is_open = false
    self:stopAnimation()
    if not self._closing_for_suspend then
        local cb = self.on_state_changed
        local finish = function()
            if cb then
                pcall(cb)
            end
            UIManager:setDirty("all", "ui")
        end
        if UIManager and type(UIManager.nextTick) == "function" then
            UIManager:nextTick(finish)
        else
            finish()
        end
    end
    self._closing_for_suspend = false
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
end

return PetScreen
