local Blitbuffer = require("ffi/blitbuffer")
local Button = require("ui/widget/button")
local ButtonDialog = require("ui/widget/buttondialog")
local CenterContainer = require("ui/widget/container/centercontainer")
local ConfirmBox = require("ui/widget/confirmbox")
local Device = require("device")
local FrameContainer = require("ui/widget/container/framecontainer")
local Font = require("ui/font")
local Geom = require("ui/geometry")
local GestureRange = require("ui/gesturerange")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local HorizontalSpan = require("ui/widget/horizontalspan")
local ImageWidget = require("ui/widget/imagewidget")
local InfoMessage = require("ui/widget/infomessage")
local InputContainer = require("ui/widget/container/inputcontainer")
local InputDialog = require("ui/widget/inputdialog")
local LeftContainer = require("ui/widget/container/leftcontainer")
local LineWidget = require("ui/widget/linewidget")
local ProgressWidget = require("ui/widget/progresswidget")
local RightContainer = require("ui/widget/container/rightcontainer")
local Size = require("ui/size")
local SpinWidget = require("ui/widget/spinwidget")
local TextBoxWidget = require("ui/widget/textboxwidget")
local TextViewer = require("ui/widget/textviewer")
local TextWidget = require("ui/widget/textwidget")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Screen = Device.screen

local Engine = require("kindlepet/engine")
local FeedDialog = require("kindlepet/feed_dialog")
local GoalPopup = require("kindlepet/goal_popup")
local I18n = require("kindlepet/i18n")
local MinigameDialog = require("kindlepet/minigame_dialog")
local MoodMenuDialog = require("kindlepet/mood_menu_dialog")
local ReadingTracker = require("kindlepet/reading_tracker")
local RpsDialog = require("kindlepet/rps_dialog")
local Storage = require("kindlepet/storage")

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

local IDLE_SEQUENCES = {
    egg = {
        { "egg", 2.0 },
        { "egg_wiggle", 0.45 },
    },
    happy = {
        { "happy", 2.2 },
        { "happy_blink", 0.4 },
        { "happy", 1.8 },
        { "happy_talk", 0.65 },
    },
    sad = {
        { "sad", 2.4 },
        { "sad_blink", 0.5 },
    },
}

local ACTION_SEQUENCES = {
    eat = {
        { "eat2", 0.45 },
        { "eat", 0.45 },
        { "eat2", 0.5 },
        { "happy_talk", 0.55 },
    },
    joy = {
        { "happy_blink", 0.4 },
        { "happy_talk", 0.55 },
        { "happy_blink", 0.4 },
        { "happy_talk", 0.55 },
    },
}

function PetScreen:init()
    self.covers_fullscreen = true
    self.sprite_dir = Engine.getSpriteDir(self.plugin_dir, self.state)
    self.mood_override = nil
    self.caption_override = self.initial_caption
    self.is_open = true
    self.anim_paused = false
    self.anim_task = nil
    self.anim_index = 1
    self.action_anim_queue = nil
    self.current_frame = nil
    self.tap_targets = {}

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

local function pointInDimen(d, pos)
    if not d or not pos then
        return false
    end
    return d.x and d.y and d.w and d.h
        and pos.x >= d.x and pos.x <= d.x + d.w
        and pos.y >= d.y and pos.y <= d.y + d.h
end

function PetScreen:onTap(_, ges)
    if ges and ges.pos and self.tap_targets then
        for _, target in ipairs(self.tap_targets) do
            if pointInDimen(target.widget and target.widget.dimen, ges.pos) then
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
    if self.anim_task then
        UIManager:unschedule(self.anim_task)
        self.anim_task = nil
    end
end

function PetScreen:pauseAnimation()
    self.anim_paused = true
    self:stopAnimation()
end

function PetScreen:getIdleSequence()
    local pet = self.state and self.state.pet
    if not pet or not pet.alive then
        return nil
    end
    if pet.stage == "egg" then
        return IDLE_SEQUENCES.egg
    end
    return IDLE_SEQUENCES[Engine.getBaseMood(pet)]
end

function PetScreen:swapSpriteFrame(frame_name)
    if not self.is_open or self.anim_paused or not self.pet_sprite_holder or not self.sprite_size then
        return
    end
    if self.current_frame == frame_name then
        return
    end
    local sprite_file = Engine.getSpriteName(self.state.pet, frame_name)
    if self.pet_sprite_holder[1] then
        self.pet_sprite_holder[1]:free()
    end
    self.pet_sprite_holder[1] = ImageWidget:new{
        file = self.sprite_dir .. sprite_file,
        width = self.sprite_size,
        height = self.sprite_size,
    }
    self.current_frame = frame_name
    local d = self.pet_sprite_holder.dimen
    if d and d.x ~= nil and d.y ~= nil then
        UIManager:setDirty(self, function()
            return "fast", d
        end)
    else
        UIManager:setDirty(self, "ui")
    end
end

function PetScreen:scheduleIdleAfterInitialPaint()
    self:stopAnimation()
    if not self.is_open or self.anim_paused then
        return
    end
    if not self.state or not self.state.settings or self.state.settings.animations_enabled == false then
        return
    end
    local seq = self:getIdleSequence()
    if not seq or #seq == 0 then
        return
    end
    self.anim_index = (#seq >= 2) and 2 or 1
    local first_delay = seq[1][2] or 1.8
    self.anim_task = function()
        self.anim_task = nil
        self:scheduleNextAnimTick()
    end
    UIManager:scheduleIn(first_delay, self.anim_task)
end

function PetScreen:scheduleNextAnimTick()
    self:stopAnimation()
    if not self.is_open or self.anim_paused then
        return
    end
    if not self.state or not self.state.settings or self.state.settings.animations_enabled == false then
        return
    end
    local pet = self.state.pet
    if not pet or not pet.alive then
        return
    end

    local next_frame, delay
    if self.action_anim_queue and #self.action_anim_queue > 0 then
        local step = table.remove(self.action_anim_queue, 1)
        next_frame, delay = step[1], step[2]
        if #self.action_anim_queue == 0 then
            self.action_anim_queue = nil
            self.mood_override = nil
            self.anim_index = 1
        end
    else
        local seq = self:getIdleSequence()
        if not seq or #seq == 0 then
            return
        end
        if self.anim_index > #seq then
            self.anim_index = 1
        end
        local step = seq[self.anim_index]
        next_frame, delay = step[1], step[2]
        self.anim_index = (self.anim_index % #seq) + 1
    end

    self:swapSpriteFrame(next_frame)

    self.anim_task = function()
        self.anim_task = nil
        self:scheduleNextAnimTick()
    end
    UIManager:scheduleIn(delay, self.anim_task)
end

function PetScreen:resumeAnimation()
    self.anim_paused = false
    if not self.is_open then
        return
    end
    if not self.state or not self.state.settings or self.state.settings.animations_enabled == false then
        return
    end
    if not self.state.pet or not self.state.pet.alive then
        return
    end
    self:scheduleIdleAfterInitialPaint()
end

function PetScreen:playActionAnimation(kind)
    local template = ACTION_SEQUENCES[kind]
    if not template then
        return
    end
    self:stopAnimation()
    self.action_anim_queue = {}
    for _, step in ipairs(template) do
        table.insert(self.action_anim_queue, { step[1], step[2] })
    end
    self.anim_paused = false
    -- Wait briefly so the full-screen repaint settles before starting fast frame swaps
    self.anim_task = function()
        self.anim_task = nil
        self:scheduleNextAnimTick()
    end
    UIManager:scheduleIn(0.35, self.anim_task)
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
    self.anim_index = 1
    self.action_anim_queue = nil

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

function PetScreen:getDefaultStatusCaption(lang)
    local pet = self.state.pet
    local t = I18n.t
    if pet.stage == "egg" then
        return t(lang, "status_egg")
    elseif not pet.alive then
        return t(lang, "status_dead", pet.name, Engine.getPetAgeDays(pet, os.time()))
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

local function statToLevel(val)
    local clamped = math.max(0, math.min(100, tonumber(val) or 0))
    if clamped <= 0 then
        return 0
    end
    return math.max(1, math.min(10, math.floor((clamped + 5) / 10)))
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
                file = string.format("%sstat_%s_%d.png", self.sprite_dir, kind, statToLevel(value)),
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

function PetScreen:buildStatRow(label_text, value, row_width, bar_height)
    local clamped = math.max(0, math.min(100, math.floor(value + 0.5)))
    local label_w = math.floor(row_width * 0.24)
    local pct_w = math.floor(row_width * 0.16)
    local bar_w = row_width - label_w - pct_w - Size.padding.default * 2

    local label_tw = TextWidget:new{
        text = label_text,
        face = Font:getFace("smallinfofont"),
        bold = true,
        max_width = label_w,
    }
    local pct_tw = TextWidget:new{
        text = string.format("%d%%", clamped),
        face = Font:getFace("smallinfofont"),
        max_width = pct_w,
    }
    local row_h = math.max(bar_height, label_tw:getSize().h, pct_tw:getSize().h) + Screen:scaleBySize(4)

    local label = LeftContainer:new{
        dimen = Geom:new{ w = label_w, h = row_h },
        label_tw,
    }

    local bar = ProgressWidget:new{
        width = bar_w,
        height = bar_height,
        percentage = clamped / 100,
        margin_h = 0,
        margin_v = 0,
        bordersize = Size.border.thin,
        bordercolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
        fillcolor = Blitbuffer.COLOR_BLACK,
    }

    local pct = RightContainer:new{
        dimen = Geom:new{ w = pct_w, h = row_h },
        pct_tw,
    }

    return HorizontalGroup:new{
        align = "center",
        label,
        HorizontalSpan:new{ width = Size.padding.default },
        bar,
        HorizontalSpan:new{ width = Size.padding.default },
        pct,
    }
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
        age_str = t(lang, "egg_ready")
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

    local header_icon_size = Screen:scaleBySize(34)
    local header_icon_pad = Size.padding.default
    local btn_memorial = self:buildIconTapTarget("icon_history.png", header_icon_size, header_icon_pad, function()
        self:showMemorialDialog()
    end)
    local btn_settings = self:buildIconTapTarget("icon_settings.png", header_icon_size, header_icon_pad, function()
        self:showSettingsDialog()
    end)
    local btn_close = self:buildIconTapTarget("icon_close.png", header_icon_size, header_icon_pad, function()
        self:closeScreen()
    end)

    local header_btns = HorizontalGroup:new{
        align = "center",
        btn_memorial,
        HorizontalSpan:new{ width = Size.padding.default },
        btn_settings,
        HorizontalSpan:new{ width = Size.padding.default },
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

    -- 2. Reading progress card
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
    local reading_card = FrameContainer:new{
        width = content_w,
        background = Blitbuffer.COLOR_WHITE,
        bordersize = Size.border.thin,
        radius = Size.radius.default,
        padding = Size.padding.default,
        VerticalGroup:new{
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
        },
    }

    -- 3. Pet Stage Viewport (clean bordered box with bigger pet)
    local sprite_size = math.floor(math.min(sw * 0.56, sh * 0.34))
    local badge_size = Screen:scaleBySize(34)
    local poop_size = Screen:scaleBySize(34)

    local badge_file = Engine.getStatusBadge(pet)
    local badge_row_w = content_w - Size.padding.default * 2 - Size.border.window * 2
    local badge_widget
    if badge_file then
        badge_widget = ImageWidget:new{
            file = self.sprite_dir .. badge_file,
            width = badge_size,
            height = badge_size,
        }
    else
        badge_widget = VerticalSpan:new{ width = badge_size }
    end
    local top_badge_row = RightContainer:new{
        dimen = Geom:new{ w = badge_row_w, h = badge_size },
        badge_widget,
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
        table.insert(self.tap_targets, {
            widget = self.pet_sprite_holder,
            callback = function()
                self:showNameDialog(true)
            end,
        })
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
        bordersize = Size.border.window,
        radius = Size.radius.window,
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

    -- 5. Action Buttons (shown only for egg hatch or memorial/new egg; live pet uses direct taps)
    local btn_gap = Size.padding.default
    local half_btn_w = math.floor((content_w - btn_gap) / 2)
    local action_group = nil
    if pet.stage == "egg" then
        action_group = Button:new{
            text = t(lang, "btn_hatch"),
            width = content_w,
            bordersize = Size.border.button,
            radius = Size.radius.button,
            padding_v = Size.padding.large,
            text_font_size = 20,
            show_parent = self,
            callback = function()
                self:showNameDialog(true)
            end,
        }
    elseif not pet.alive then
        action_group = HorizontalGroup:new{
            align = "center",
            Button:new{
                text = t(lang, "btn_new_egg"),
                width = half_btn_w,
                bordersize = Size.border.button,
                radius = Size.radius.button,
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
                bordersize = Size.border.button,
                radius = Size.radius.button,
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

function PetScreen:showFeedDialog()
    self:pauseAnimation()
    local lang = self:getLang()
    local t = I18n.t
    local total = Engine.getTotalFoodCount(self.state)
    local hint_text = nil
    if total <= 0 then
        local today_min = math.floor(self.today_seconds / 60)
        local goal_min = self.state.settings.daily_goal_minutes or 30
        local rem = (today_min >= goal_min)
            and (goal_min - (today_min % goal_min))
            or math.max(1, goal_min - today_min)
        hint_text = t(lang, "feed_empty_short", rem)
    end

    local dlg = FeedDialog:new{
        plugin_dir = self.plugin_dir,
        sprite_dir = self.sprite_dir,
        state = self.state,
        lang = lang,
        hint_text = hint_text,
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
end

function PetScreen:showNameDialog(is_hatching)
    self:pauseAnimation()
    local lang = self:getLang()
    local t = I18n.t
    local initial_input = is_hatching and "" or (self.state.pet.name or "")
    local dlg
    dlg = InputDialog:new{
        title = t(lang, "name_title"),
        input = initial_input,
        input_hint = t(lang, "name_hint"),
        buttons = {
            {
                {
                    text = t(lang, "btn_cancel"),
                    id = "close",
                    callback = function()
                        UIManager:close(dlg)
                        self:resumeAnimation()
                    end,
                },
                {
                    text = t(lang, "btn_ok"),
                    is_enter_default = true,
                    callback = function()
                        local entered = dlg:getInputText()
                        UIManager:close(dlg)
                        self:mutateAndRefresh(function(state, now)
                            if is_hatching and state.pet.stage == "egg" then
                                local res = Engine.hatchEgg(state, entered, now)
                                local sp_name = t(lang, Engine.getSpeciesLabelKey(res.species))
                                return t(lang, "msg_hatched", res.name, sp_name), "happy_talk", "joy"
                            else
                                local new_name = Engine.renamePet(state, entered)
                                return t(lang, "msg_renamed", new_name), nil, nil
                            end
                        end)
                    end,
                },
            },
        },
    }
    UIManager:show(dlg)
    dlg:onShowKeyboard()
end

function PetScreen:startNewEggFlow()
    local lang = self:getLang()
    self:mutateAndRefresh(function(state, now)
        Engine.startNewEgg(state, now, true)
        return I18n.t(lang, "msg_new_egg"), "egg", nil
    end)
end

function PetScreen:showSettingsDialog()
    self:pauseAnimation()
    local lang = self:getLang()
    local t = I18n.t

    local dlg
    local settings_buttons = {
        {
            {
                text = t(lang, "setting_cat_general"),
                callback = function()
                    UIManager:close(dlg)
                    self:showGeneralSettingsDialog()
                end,
            },
        },
        {
            {
                text = t(lang, "setting_cat_pet"),
                callback = function()
                    UIManager:close(dlg)
                    self:showPetSettingsDialog()
                end,
            },
        },
    }

    local ok_kit, Kit = pcall(require, "lib/bookshelf_module_kit")
    local has_bookshelf_shelf = ok_kit and type(Kit) == "table" and Kit.setOnHomeShelf ~= nil and Kit.onHomeShelf ~= nil
    if has_bookshelf_shelf then
        local is_on_shelf = Kit.onHomeShelf("kindlepet_pet") == true
        local shelf_val_label = is_on_shelf and t(lang, "val_on") or t(lang, "val_off")
        table.insert(settings_buttons, {
            {
                text = t(lang, "setting_bookshelf_shelf", shelf_val_label),
                callback = function()
                    UIManager:close(dlg)
                    local ok_call, ok_set = pcall(Kit.setOnHomeShelf, "kindlepet_pet", not is_on_shelf)
                    local msg_key
                    if ok_call and ok_set then
                        msg_key = (not is_on_shelf) and "bookshelf_shelf_added" or "bookshelf_shelf_removed"
                    else
                        msg_key = "bookshelf_shelf_failed"
                    end
                    UIManager:show(InfoMessage:new{
                        text = t(lang, msg_key),
                        timeout = 2,
                        dismiss_callback = function()
                            if self.is_open then
                                self:showSettingsDialog()
                            end
                        end,
                    })
                end,
            },
        })
    end

    table.insert(settings_buttons, {
        {
            text = t(lang, "setting_instructions"),
            callback = function()
                UIManager:close(dlg)
                self:showInstructionsDialog()
            end,
        },
    })
    table.insert(settings_buttons, {
        {
            text = t(lang, "btn_close"),
            callback = function()
                UIManager:close(dlg)
                self:resumeAnimation()
            end,
        },
    })

    dlg = ButtonDialog:new{
        title = t(lang, "settings_title"),
        tap_close_callback = function()
            self:resumeAnimation()
        end,
        buttons = settings_buttons,
    }
    UIManager:show(dlg)
end

function PetScreen:showGeneralSettingsDialog()
    self:pauseAnimation()
    local lang = self:getLang()
    local t = I18n.t
    local cur_lang_setting = self.state.settings.language or "es"
    local lang_display
    if cur_lang_setting == "es" then
        lang_display = t(lang, "lang_name_es")
    elseif cur_lang_setting == "en" then
        lang_display = t(lang, "lang_name_en")
    elseif cur_lang_setting == "fr" then
        lang_display = t(lang, "lang_name_fr")
    else
        local resolved_key = "lang_name_es"
        if lang == "en" then
            resolved_key = "lang_name_en"
        elseif lang == "fr" then
            resolved_key = "lang_name_fr"
        end
        lang_display = t(lang, "lang_name_auto", t(lang, resolved_key))
    end

    local anim_enabled = self.state.settings.animations_enabled ~= false
    local anim_label = anim_enabled and t(lang, "val_on") or t(lang, "val_off")

    local cur_color_mode = self.state.settings.color_mode or "auto"
    local color_display
    if cur_color_mode == "color" then
        color_display = t(lang, "color_mode_color")
    elseif cur_color_mode == "bw" then
        color_display = t(lang, "color_mode_bw")
    else
        local resolved_col = Engine.isDeviceColorSupported()
            and t(lang, "color_mode_color")
            or t(lang, "color_mode_bw")
        color_display = t(lang, "color_mode_auto", resolved_col)
    end

    local source_label = self.reading_source == "statistics"
        and t(lang, "source_statistics")
        or t(lang, "source_session")

    local dlg
    local buttons = {
        {
            {
                text = t(lang, "setting_goal", self.state.settings.daily_goal_minutes or 30),
                callback = function()
                    UIManager:close(dlg)
                    self:showGoalSpinDialog()
                end,
            },
        },
        {
            {
                text = t(lang, "setting_lang", lang_display),
                callback = function()
                    UIManager:close(dlg)
                    local next_lang = "en"
                    if cur_lang_setting == "es" then
                        next_lang = "en"
                    elseif cur_lang_setting == "en" then
                        next_lang = "fr"
                    elseif cur_lang_setting == "fr" then
                        next_lang = "auto"
                    else
                        next_lang = "es"
                    end
                    self:mutateAndRefresh(function(state)
                        state.settings.language = next_lang
                        return nil, nil, nil
                    end, nil, function()
                        self:showGeneralSettingsDialog()
                    end)
                end,
            },
        },
        {
            {
                text = t(lang, "setting_color_mode", color_display),
                callback = function()
                    UIManager:close(dlg)
                    local next_mode = "color"
                    if cur_color_mode == "auto" then
                        next_mode = "color"
                    elseif cur_color_mode == "color" then
                        next_mode = "bw"
                    else
                        next_mode = "auto"
                    end
                    self:mutateAndRefresh(function(state)
                        state.settings.color_mode = next_mode
                        return nil, nil, nil
                    end, nil, function()
                        self:showGeneralSettingsDialog()
                    end)
                end,
            },
        },
        {
            {
                text = t(lang, "setting_animations", anim_label),
                callback = function()
                    UIManager:close(dlg)
                    self:mutateAndRefresh(function(state)
                        state.settings.animations_enabled = not (state.settings.animations_enabled ~= false)
                        return nil, nil, nil
                    end, nil, function()
                        self:showGeneralSettingsDialog()
                    end)
                end,
            },
        },
        {
            {
                text = t(lang, "setting_test_popup"),
                callback = function()
                    UIManager:close(dlg)
                    self:previewGoalPopup()
                end,
            },
        },
        {
            {
                text = t(lang, "setting_source", source_label),
                callback = function()
                    UIManager:close(dlg)
                    self:showGeneralSettingsDialog()
                end,
            },
        },
        {
            {
                text = t(lang, "btn_back"),
                callback = function()
                    UIManager:close(dlg)
                    self:showSettingsDialog()
                end,
            },
        },
    }

    dlg = ButtonDialog:new{
        title = t(lang, "setting_cat_general"),
        tap_close_callback = function()
            self:resumeAnimation()
        end,
        buttons = buttons,
    }
    UIManager:show(dlg)
end

function PetScreen:showPetSettingsDialog()
    self:pauseAnimation()
    local lang = self:getLang()
    local t = I18n.t
    local dlg
    local buttons = {}

    if self.state.pet.stage ~= "egg" then
        table.insert(buttons, {
            {
                text = t(lang, "setting_rename", self.state.pet.name),
                callback = function()
                    UIManager:close(dlg)
                    self:showNameDialog(false)
                end,
            },
        })
    end

    table.insert(buttons, {
        {
            text = t(lang, "setting_reset"),
            callback = function()
                UIManager:close(dlg)
                UIManager:show(ConfirmBox:new{
                    text = t(lang, "setting_reset_confirm"),
                    ok_text = t(lang, "btn_ok"),
                    cancel_text = t(lang, "btn_cancel"),
                    ok_callback = function()
                        self:startNewEggFlow()
                    end,
                    cancel_callback = function()
                        self:showPetSettingsDialog()
                    end,
                })
            end,
        },
    })
    table.insert(buttons, {
        {
            text = t(lang, "btn_back"),
            callback = function()
                UIManager:close(dlg)
                self:showSettingsDialog()
            end,
        },
    })

    dlg = ButtonDialog:new{
        title = t(lang, "setting_cat_pet"),
        tap_close_callback = function()
            self:resumeAnimation()
        end,
        buttons = buttons,
    }
    UIManager:show(dlg)
end

function PetScreen:previewGoalPopup()
    self:pauseAnimation()
    local lang = self:getLang()
    local sample_foods = I18n.t(lang, "food_apple") .. " x1, " .. I18n.t(lang, "food_onigiri") .. " x1"
    local streak = (self.state and self.state.reading and self.state.reading.streak_days) or 0
    local streak_days = streak > 0 and streak or 3
    local streak_text = I18n.t(lang, "goal_popup_streak", streak_days, I18n.t(lang, "food_cake"))
    pcall(function()
        local popup = GoalPopup:new{
            plugin_dir = self.plugin_dir,
            sprite_dir = self.sprite_dir,
            state = self.state,
            pet = self.state.pet,
            title = I18n.t(lang, "goal_popup_title"),
            subtitle = I18n.t(lang, "goal_popup_foods", sample_foods),
            streak_text = streak_text,
            timeout = 5,
        }
        UIManager:show(popup)
    end)
    self:resumeAnimation()
end

function PetScreen:showInstructionsDialog()
    self:pauseAnimation()
    local lang = self:getLang()
    local t = I18n.t
    local title_str = t(lang, "instructions_title")
    local body_str = t(lang, "instructions_body")
    local ok = pcall(function()
        local viewer = TextViewer:new{
            title = title_str,
            text = body_str,
            show_menu = false,
            justified = false,
            close_callback = function()
                self:resumeAnimation()
            end,
        }
        UIManager:show(viewer)
    end)
    if not ok then
        UIManager:show(InfoMessage:new{
            text = title_str .. "\n\n" .. body_str,
            dismiss_callback = function()
                self:resumeAnimation()
            end,
        })
    end
end

function PetScreen:showGoalSpinDialog()
    self:pauseAnimation()
    local lang = self:getLang()
    local t = I18n.t
    local spin = SpinWidget:new{
        title_text = t(lang, "setting_goal_title"),
        info_text = t(lang, "setting_goal_info"),
        value = self.state.settings.daily_goal_minutes or 30,
        value_min = 5,
        value_max = 240,
        value_step = 5,
        value_hold_step = 15,
        ok_text = t(lang, "btn_ok"),
        cancel_text = t(lang, "btn_cancel"),
        callback = function(spin_widget)
            local new_goal = spin_widget.value
            self:mutateAndRefresh(function(state)
                state.settings.daily_goal_minutes = new_goal
                return nil, nil, nil
            end)
        end,
        cancel_callback = function()
            self:resumeAnimation()
        end,
    }
    UIManager:show(spin)
end

function PetScreen:showMemorialDialog()
    self:pauseAnimation()
    local lang = self:getLang()
    local t = I18n.t
    local memorial = self.state.memorial or {}
    if #memorial == 0 then
        UIManager:show(InfoMessage:new{
            text = t(lang, "memorial_empty"),
            dismiss_callback = function()
                self:resumeAnimation()
            end,
        })
        return
    end

    local lines = { t(lang, "memorial_title"), "" }
    for _, entry in ipairs(memorial) do
        local stage_key = Engine.getStageLabelKey({
            alive = true,
            stage = entry.stage or "baby",
        })
        local stage_label = t(lang, stage_key)
        local descriptor = stage_label
        if entry.species then
            descriptor = t(
                lang,
                "header_species_stage",
                t(lang, Engine.getSpeciesLabelKey(entry.species)),
                stage_label
            )
        end
        local date_str = os.date("%Y-%m-%d", entry.died_at or os.time())
        table.insert(lines, t(
            lang,
            "memorial_entry",
            entry.name or "Mochi",
            descriptor,
            entry.age_days or 0,
            entry.reading_minutes or 0,
            date_str
        ))
    end

    UIManager:show(InfoMessage:new{
        text = table.concat(lines, "\n"),
        dismiss_callback = function()
            self:resumeAnimation()
        end,
    })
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
