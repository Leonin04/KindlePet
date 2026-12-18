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

local RpsDialog = InputContainer:extend{
    name = "kindlepet_rps_dialog",
    lang = "es",
    pet_name = "Mochi",
    plugin_dir = "",
    sprite_dir = "",
    state = nil,
    pet_sprite = "cat_baby_happy.png",
    pet_sprite_talk = nil,
    target_dimen = nil,
    on_round_complete = nil, -- function(won) called once on win or loss
    on_close_callback = nil,
}

local CHOICES = { "rock", "paper", "scissors" }

local BEATS = {
    rock = "scissors",
    paper = "rock",
    scissors = "paper",
}

function RpsDialog:init()
    Engine.ensureRngSeeded()
    self.is_open = true
    self.covers_fullscreen = false
    self.choice_targets = {}
    if not self.sprite_dir or self.sprite_dir == "" then
        self.sprite_dir = Engine.getSpriteDir(self.plugin_dir, self.state)
    end
    self.pet_sprite_talk = self.pet_sprite_talk or self.pet_sprite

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

    self:startNewRound(false)
end

function RpsDialog:onTap(_, ges)
    if ges and ges.pos then
        if self.frame and self.frame.dimen and not UIHelpers.pointInDimen(self.frame.dimen, ges.pos) then
            self:closeDialog()
            return true
        end
        if self.phase == "pick" and self.choice_targets then
            for _, target in ipairs(self.choice_targets) do
                if UIHelpers.pointInDimen(target.widget and target.widget.dimen, ges.pos) then
                    self:playChoice(target.choice)
                    return true
                end
            end
        end
    end
    return true
end

function RpsDialog:startNewRound(trigger_dirty)
    self.phase = "pick"
    self.user_choice = nil
    self.pet_choice = nil
    self.outcome = nil -- "win" | "lose" | "tie"

    self:buildLayout()
    if trigger_dirty then
        UIManager:setDirty(self, "ui")
    end
end

function RpsDialog:playChoice(user_choice)
    if self.phase ~= "pick" then
        return
    end
    Engine.ensureRngSeeded()
    local pet_choice = CHOICES[math.random(1, #CHOICES)]
    self.user_choice = user_choice
    self.pet_choice = pet_choice

    if user_choice == pet_choice then
        self.outcome = "tie"
        -- Tie keeps phase = "pick" for a free rematch without counting against daily reward cap
    elseif BEATS[user_choice] == pet_choice then
        self.outcome = "win"
        self.phase = "result"
        if self.on_round_complete then
            self.on_round_complete(true)
        end
    else
        self.outcome = "lose"
        self.phase = "result"
        if self.on_round_complete then
            self.on_round_complete(false)
        end
    end

    self:buildLayout()
    UIManager:setDirty(self, "ui")
end

function RpsDialog:getChoiceLabel(choice)
    local t = I18n.t
    if choice == "rock" then
        return t(self.lang, "rps_rock")
    elseif choice == "paper" then
        return t(self.lang, "rps_paper")
    elseif choice == "scissors" then
        return t(self.lang, "rps_scissors")
    end
    return "?"
end

function RpsDialog:getStatusText()
    local t = I18n.t
    if self.outcome == "win" then
        return t(self.lang, "rps_win", self:getChoiceLabel(self.user_choice), self:getChoiceLabel(self.pet_choice))
    elseif self.outcome == "lose" then
        return t(self.lang, "rps_lose", self:getChoiceLabel(self.pet_choice), self:getChoiceLabel(self.user_choice))
    elseif self.outcome == "tie" then
        return t(self.lang, "rps_tie", self:getChoiceLabel(self.user_choice))
    end
    return t(self.lang, "rps_prompt", self.pet_name)
end

function RpsDialog:buildChoiceCard(label_text, choice, img_size, highlighted)
    local sprite_file = choice and ("rps_" .. choice .. ".png") or "rps_unknown.png"
    local border_w = highlighted and UIHelpers.STYLE.card_border_highlight or UIHelpers.STYLE.card_border

    local label_tw = TextWidget:new{
        text = label_text,
        face = Font:getFace("smallinfofont", 15),
        bold = true,
    }

    local img = ImageWidget:new{
        file = self.sprite_dir .. sprite_file,
        width = img_size,
        height = img_size,
        alpha = true,
    }

    local choice_name = choice and self:getChoiceLabel(choice) or "?"
    local choice_tw = TextWidget:new{
        text = choice_name,
        face = Font:getFace("x_smallinfofont", 14),
    }

    return FrameContainer:new{
        background = Blitbuffer.COLOR_WHITE,
        bordersize = border_w,
        radius = UIHelpers.STYLE.card_radius,
        padding = Size.padding.small,
        VerticalGroup:new{
            align = "center",
            label_tw,
            VerticalSpan:new{ width = Size.padding.tiny },
            img,
            VerticalSpan:new{ width = Size.padding.tiny },
            choice_tw,
        },
    }
end

function RpsDialog:buildIconButton(choice, btn_w, icon_size)
    local card = FrameContainer:new{
        width = btn_w,
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        bordersize = UIHelpers.STYLE.card_border,
        radius = UIHelpers.STYLE.card_radius,
        padding = Size.padding.small,
        CenterContainer:new{
            dimen = Geom:new{
                w = math.max(icon_size, btn_w - (Size.padding.small + UIHelpers.STYLE.card_border) * 2),
                h = icon_size,
            },
            ImageWidget:new{
                file = self.sprite_dir .. "rps_" .. choice .. ".png",
                width = icon_size,
                height = icon_size,
                alpha = true,
            },
        },
    }
    table.insert(self.choice_targets, {
        widget = card,
        choice = choice,
    })
    return card
end

function RpsDialog:buildLayout()
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
    self.choice_targets = {}

    local t = I18n.t
    local dialog_w, stage_box_h = UIHelpers.resolveStageBoxDimen(self.target_dimen)
    local frame_inner_w = dialog_w - UIHelpers.STYLE.window_border * 2
    local inner_pad = Size.padding.default
    local inner_width = frame_inner_w - inner_pad * 2

    local title_bar = TitleBar:new{
        width = frame_inner_w,
        title = t(self.lang, "rps_title"),
        with_bottom_line = true,
        show_parent = self,
        close_callback = function()
            self:closeDialog()
        end,
    }

    local title_h = title_bar:getSize().h
    local body_avail_h = math.max(Screen:scaleBySize(220), stage_box_h - title_h - UIHelpers.STYLE.window_border * 2)

    local pet_sprite_file = (self.outcome == "win" or self.outcome == "tie")
        and self.pet_sprite_talk
        or self.pet_sprite
    local pet_thumb_size = math.max(Screen:scaleBySize(52), math.min(Screen:scaleBySize(68), math.floor(body_avail_h * 0.22)))
    local pet_img = ImageWidget:new{
        file = self.sprite_dir .. pet_sprite_file,
        width = pet_thumb_size,
        height = pet_thumb_size,
    }

    local card_img_size = math.max(Screen:scaleBySize(44), math.min(Screen:scaleBySize(72), math.floor(body_avail_h * 0.25)))
    local card_gap = Size.padding.default
    local cards_row = HorizontalGroup:new{
        align = "center",
        self:buildChoiceCard(t(self.lang, "rps_you"), self.user_choice, card_img_size, self.outcome == "win"),
        HorizontalSpan:new{ width = card_gap },
        self:buildChoiceCard(self.pet_name, self.pet_choice, card_img_size, self.outcome == "lose"),
    }

    local feedback_label = TextBoxWidget:new{
        text = self:getStatusText(),
        face = Font:getFace("smallinfofont", 15),
        width = inner_width,
        alignment = "center",
    }

    local bottom_area
    if self.phase == "pick" then
        local btn_gap = Size.padding.small
        local btn_w = math.floor((inner_width - btn_gap * 2) / 3)
        local btn_icon_size = math.max(Screen:scaleBySize(34), math.min(Screen:scaleBySize(48), math.floor(body_avail_h * 0.17)))
        bottom_area = HorizontalGroup:new{
            align = "center",
            self:buildIconButton("rock", btn_w, btn_icon_size),
            HorizontalSpan:new{ width = btn_gap },
            self:buildIconButton("paper", btn_w, btn_icon_size),
            HorizontalSpan:new{ width = btn_gap },
            self:buildIconButton("scissors", btn_w, btn_icon_size),
        }
    else
        bottom_area = Button:new{
            text = t(self.lang, "btn_back"),
            width = math.floor(inner_width * 0.55),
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
        pet_img,
        VerticalSpan:new{ width = Size.padding.small },
        cards_row,
        VerticalSpan:new{ width = Size.padding.small },
        feedback_label,
        VerticalSpan:new{ width = Size.padding.small },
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

function RpsDialog:closeDialog()
    if not self.is_open then
        return
    end
    self.is_open = false
    UIManager:close(self)
    if self.on_close_callback then
        local cb = self.on_close_callback
        UIManager:nextTick(cb)
    end
end

function RpsDialog:onClose()
    self:closeDialog()
    return true
end

function RpsDialog:onSuspend()
    if self.is_open then
        self.is_open = false
        UIManager:close(self)
    end
end
RpsDialog.onEnterStandby = RpsDialog.onSuspend

function RpsDialog:onCloseWidget()
    self.is_open = false
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
end

return RpsDialog
