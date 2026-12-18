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
local Size = require("ui/size")
local TextBoxWidget = require("ui/widget/textboxwidget")
local TextWidget = require("ui/widget/textwidget")
local TitleBar = require("ui/widget/titlebar")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Screen = Device.screen

local Engine = require("kindlepet/engine")
local I18n = require("kindlepet/i18n")
local UIHelpers = require("kindlepet/ui_helpers")

local MinigameDialog = InputContainer:extend{
    name = "kindlepet_minigame",
    lang = "es",
    pet_name = "Mochi",
    sprite_dir = "",
    pet_sprite = "cat_baby_happy.png",
    pet_sprite_talk = nil,
    target_dimen = nil,
    on_round_complete = nil, -- function(won) called once when user picks a cup
    on_close_callback = nil,
}

local NUM_CUPS = 3
local TOTAL_SWAPS = 5

function MinigameDialog:init()
    Engine.ensureRngSeeded()
    self.is_open = true
    self.covers_fullscreen = false
    self.step_task = nil
    if not self.sprite_dir or self.sprite_dir == "" then
        self.sprite_dir = Engine.getSpriteDir("", nil)
    end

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

    self.pet_sprite_talk = self.pet_sprite_talk or self.pet_sprite

    self:startNewRound(false)
end

function MinigameDialog:onTap(_, ges)
    if ges and ges.pos and self.frame and self.frame.dimen and not UIHelpers.pointInDimen(self.frame.dimen, ges.pos) then
        self:closeDialog()
        return true
    end
    return true
end

function MinigameDialog:stopTimer()
    if self.step_task then
        UIManager:unschedule(self.step_task)
        self.step_task = nil
    end
end

function MinigameDialog:startNewRound(trigger_dirty)
    self:stopTimer()
    self.phase = "show"
    self.pet_pos = math.random(1, NUM_CUPS)
    self.picked_pos = nil
    self.swap_count = 0
    self.swap_a = nil
    self.swap_b = nil
    self.prev_pair = nil
    self.reward_applied = false

    self:buildLayout()
    if trigger_dirty then
        UIManager:setDirty(self, "ui")
    end
    self:scheduleStep(1.3, function()
        self:enterCoverPhase()
    end)
end

function MinigameDialog:scheduleStep(delay, fn)
    self:stopTimer()
    if not self.is_open then
        return
    end
    self.step_task = function()
        self.step_task = nil
        if self.is_open then
            fn()
        end
    end
    UIManager:scheduleIn(delay, self.step_task)
end

function MinigameDialog:enterCoverPhase()
    self.phase = "cover"
    self:buildLayout()
    UIManager:setDirty(self, "ui")
    self:scheduleStep(0.7, function()
        self:advanceShuffle()
    end)
end

function MinigameDialog:pickSwapPair()
    local pairs_list = {
        { 1, 2 },
        { 2, 3 },
        { 1, 3 },
    }
    local choices = {}
    for _, p in ipairs(pairs_list) do
        local key = p[1] .. "-" .. p[2]
        if key ~= self.prev_pair then
            table.insert(choices, p)
        end
    end
    local picked = choices[math.random(1, #choices)]
    self.prev_pair = picked[1] .. "-" .. picked[2]
    return picked[1], picked[2]
end

function MinigameDialog:advanceShuffle()
    if self.swap_count >= TOTAL_SWAPS then
        self.phase = "pick"
        self.swap_a = nil
        self.swap_b = nil
        self:buildLayout()
        UIManager:setDirty(self, "ui")
        return
    end

    self.phase = "shuffle"
    self.swap_count = self.swap_count + 1
    local a, b = self:pickSwapPair()
    self.swap_a = a
    self.swap_b = b
    if self.pet_pos == a then
        self.pet_pos = b
    elseif self.pet_pos == b then
        self.pet_pos = a
    end

    self:buildLayout()
    UIManager:setDirty(self, "ui")
    self:scheduleStep(0.75, function()
        self:advanceShuffle()
    end)
end

function MinigameDialog:pickCup(cup_idx)
    if self.phase ~= "pick" then
        return
    end
    self:stopTimer()
    self.phase = "reveal"
    self.picked_pos = cup_idx
    local won = (cup_idx == self.pet_pos)
    if not self.reward_applied then
        self.reward_applied = true
        if self.on_round_complete then
            self.on_round_complete(won)
        end
    end
    UIManager:nextTick(function()
        if self.is_open then
            self:buildLayout()
            UIManager:setDirty(self, "ui")
        end
    end)
end

function MinigameDialog:getStatusText()
    local t = I18n.t
    if self.phase == "show" then
        return t(self.lang, "game_show", self.pet_name)
    elseif self.phase == "cover" then
        return t(self.lang, "game_cover")
    elseif self.phase == "shuffle" then
        return t(self.lang, "game_shuffle", self.swap_count, TOTAL_SWAPS, self.swap_a or 1, self.swap_b or 2)
    elseif self.phase == "pick" then
        return t(self.lang, "game_pick", self.pet_name)
    elseif self.phase == "reveal" then
        if self.picked_pos == self.pet_pos then
            return t(self.lang, "game_win", self.pet_name, self.pet_pos)
        else
            return t(self.lang, "game_lose", self.pet_name, self.pet_pos)
        end
    end
    return ""
end

function MinigameDialog:buildCupSlot(idx, inner_slot_w)
    local t = I18n.t
    local sprite_file = "cup.png"
    if self.phase == "show" then
        sprite_file = (idx == self.pet_pos) and self.pet_sprite or "cup_empty.png"
    elseif self.phase == "reveal" then
        if idx == self.pet_pos then
            sprite_file = (self.picked_pos == self.pet_pos) and self.pet_sprite_talk or self.pet_sprite
        else
            sprite_file = "cup_empty.png"
        end
    end

    local is_highlighted = (self.phase == "shuffle" and (idx == self.swap_a or idx == self.swap_b))
        or (self.phase == "reveal" and idx == self.pet_pos)
    local border_w = is_highlighted and UIHelpers.STYLE.card_border_highlight or UIHelpers.STYLE.card_border

    local top_tag_text = tostring(idx)
    if self.phase == "shuffle" and (idx == self.swap_a or idx == self.swap_b) then
        top_tag_text = tostring(idx) .. " " .. t(self.lang, "game_cup_swap_tag")
    elseif self.phase == "reveal" and idx == self.picked_pos then
        top_tag_text = tostring(idx) .. " " .. t(self.lang, "game_cup_pick_tag")
    end

    local tag_widget = TextWidget:new{
        text = top_tag_text,
        face = Font:getFace("smallinfofont", 16),
        bold = is_highlighted,
        max_width = inner_slot_w,
    }

    local img = ImageWidget:new{
        file = self.sprite_dir .. sprite_file,
        width = inner_slot_w,
        height = inner_slot_w,
    }

    return FrameContainer:new{
        background = Blitbuffer.COLOR_WHITE,
        bordersize = border_w,
        radius = UIHelpers.STYLE.card_radius,
        padding = Size.padding.small,
        VerticalGroup:new{
            align = "center",
            tag_widget,
            VerticalSpan:new{ width = Size.padding.tiny },
            img,
        },
    }
end

function MinigameDialog:buildLayout()
    if self[1] then
        self[1]:free()
        self[1] = nil
    end

    local t = I18n.t
    local dialog_w, stage_box_h = UIHelpers.resolveStageBoxDimen(self.target_dimen)
    local frame_inner_w = dialog_w - UIHelpers.STYLE.window_border * 2
    local inner_pad = Size.padding.default
    local inner_width = frame_inner_w - inner_pad * 2

    local title_bar = TitleBar:new{
        width = frame_inner_w,
        title = t(self.lang, "game_title"),
        with_bottom_line = true,
        show_parent = self,
        close_callback = function()
            self:closeDialog()
        end,
    }

    local title_h = title_bar:getSize().h
    local body_avail_h = math.max(Screen:scaleBySize(210), stage_box_h - title_h - UIHelpers.STYLE.window_border * 2)

    local slot_gap = Size.padding.default
    local slot_pad_total = (Size.padding.small + UIHelpers.STYLE.card_border_highlight) * 2
    local max_slot_w = math.floor((inner_width - slot_gap * 2) / 3 - slot_pad_total)
    local max_slot_h = math.floor(body_avail_h * 0.52)
    local slot_img_size = math.max(Screen:scaleBySize(54), math.min(Screen:scaleBySize(136), max_slot_w, max_slot_h))

    local cups_row = HorizontalGroup:new{
        align = "center",
        self:buildCupSlot(1, slot_img_size),
        HorizontalSpan:new{ width = slot_gap },
        self:buildCupSlot(2, slot_img_size),
        HorizontalSpan:new{ width = slot_gap },
        self:buildCupSlot(3, slot_img_size),
    }

    local feedback_label = TextBoxWidget:new{
        text = self:getStatusText(),
        face = Font:getFace("cfont", 16),
        width = inner_width,
        alignment = "center",
    }

    local bottom_area
    if self.phase == "pick" then
        local cup_btn_w = math.floor((inner_width - slot_gap * 2) / 3)
        bottom_area = HorizontalGroup:new{
            align = "center",
            Button:new{
                text = t(self.lang, "game_btn_cup", 1),
                width = cup_btn_w,
                bordersize = UIHelpers.STYLE.card_border,
                radius = UIHelpers.STYLE.card_radius,
                padding_v = Size.padding.default,
                text_font_size = 18,
                show_parent = self,
                callback = function()
                    self:pickCup(1)
                end,
            },
            HorizontalSpan:new{ width = slot_gap },
            Button:new{
                text = t(self.lang, "game_btn_cup", 2),
                width = cup_btn_w,
                bordersize = UIHelpers.STYLE.card_border,
                radius = UIHelpers.STYLE.card_radius,
                padding_v = Size.padding.default,
                text_font_size = 18,
                show_parent = self,
                callback = function()
                    self:pickCup(2)
                end,
            },
            HorizontalSpan:new{ width = slot_gap },
            Button:new{
                text = t(self.lang, "game_btn_cup", 3),
                width = cup_btn_w,
                bordersize = UIHelpers.STYLE.card_border,
                radius = UIHelpers.STYLE.card_radius,
                padding_v = Size.padding.default,
                text_font_size = 18,
                show_parent = self,
                callback = function()
                    self:pickCup(3)
                end,
            },
        }
    elseif self.phase == "reveal" then
        bottom_area = Button:new{
            text = t(self.lang, "btn_back"),
            width = math.floor(inner_width * 0.55),
            bordersize = UIHelpers.STYLE.card_border,
            radius = UIHelpers.STYLE.card_radius,
            padding_v = Size.padding.default,
            text_font_size = 17,
            show_parent = self,
            callback = function()
                self:closeDialog()
            end,
        }
    else
        bottom_area = Button:new{
            text = t(self.lang, "btn_cancel"),
            width = math.floor(inner_width * 0.5),
            bordersize = UIHelpers.STYLE.card_border,
            radius = UIHelpers.STYLE.card_radius,
            padding_v = Size.padding.small,
            text_font_size = 16,
            show_parent = self,
            callback = function()
                self:closeDialog()
            end,
        }
    end

    local body_col = VerticalGroup:new{
        align = "center",
        cups_row,
        VerticalSpan:new{ width = Size.padding.default },
        feedback_label,
        VerticalSpan:new{ width = Size.padding.default },
        bottom_area,
    }

    local body_h = math.max(body_col:getSize().h + inner_pad * 2, body_avail_h)
    local dialog_h = title_h + body_h + UIHelpers.STYLE.window_border * 2

    local body = CenterContainer:new{
        dimen = Geom:new{ w = frame_inner_w, h = body_h },
        body_col,
    }

    self.frame = FrameContainer:new{
        width = dialog_w,
        height = dialog_h,
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        bordersize = UIHelpers.STYLE.window_border,
        radius = UIHelpers.STYLE.window_radius,
        padding = 0,
        VerticalGroup:new{
            align = "center",
            title_bar,
            body,
        },
    }

    self[1] = UIHelpers.positionInStageBox(self.frame, self.target_dimen, dialog_w, dialog_h)
    self.dimen = self[1].dimen
end

function MinigameDialog:closeDialog()
    if not self.is_open then
        return
    end
    self.is_open = false
    self:stopTimer()
    UIManager:close(self)
    if self.on_close_callback then
        local cb = self.on_close_callback
        UIManager:nextTick(cb)
    end
end

function MinigameDialog:onClose()
    self:closeDialog()
    return true
end

function MinigameDialog:onSuspend()
    -- Close silently before sleep (no on_close_callback); keep propagating.
    if self.is_open then
        self.is_open = false
        self:stopTimer()
        UIManager:close(self)
    end
end
MinigameDialog.onEnterStandby = MinigameDialog.onSuspend

function MinigameDialog:onCloseWidget()
    self.is_open = false
    self:stopTimer()
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
end

return MinigameDialog
