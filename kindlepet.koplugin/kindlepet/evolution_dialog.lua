local Blitbuffer = require("ffi/blitbuffer")
local CenterContainer = require("ui/widget/container/centercontainer")
local Device = require("device")
local Font = require("ui/font")
local FrameContainer = require("ui/widget/container/framecontainer")
local Geom = require("ui/geometry")
local GestureRange = require("ui/gesturerange")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local HorizontalSpan = require("ui/widget/horizontalspan")
local ImageWidget = require("ui/widget/imagewidget")
local InputContainer = require("ui/widget/container/inputcontainer")
local ProgressWidget = require("ui/widget/progresswidget")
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

local EvolutionDialog = InputContainer:extend{
    name = "kindlepet_evolution_dialog",
    plugin_dir = "",
    sprite_dir = "",
    state = nil,
    info = nil,
    lang = "es",
    target_dimen = nil,
    on_close = nil,
}

function EvolutionDialog:init()
    if not self.sprite_dir or self.sprite_dir == "" then
        self.sprite_dir = Engine.getSpriteDir(self.plugin_dir, self.state)
    end
    self.is_open = true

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
end

function EvolutionDialog:buildStageCard(species, stage, label, card_w, sprite_size, is_silhouette)
    local pad = Size.padding.small
    local border = UIHelpers.STYLE.card_border
    local inner_w = math.max(50, card_w - pad * 2 - border * 2)
    local suffix = is_silhouette and "silhouette" or "happy"
    local img = ImageWidget:new{
        file = string.format("%s%s_%s_%s.png", self.sprite_dir, species, stage, suffix),
        width = sprite_size,
        height = sprite_size,
        alpha = true,
    }
    local lbl = TextWidget:new{
        text = label,
        face = Font:getFace("smallinfofont", 15),
        bold = true,
        fgcolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
        max_width = inner_w,
    }
    return FrameContainer:new{
        width = card_w,
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        bordersize = border,
        radius = UIHelpers.STYLE.card_radius,
        padding = pad,
        CenterContainer:new{
            dimen = Geom:new{ w = inner_w, h = sprite_size + Screen:scaleBySize(4) + lbl:getSize().h },
            VerticalGroup:new{
                align = "center",
                img,
                VerticalSpan:new{ width = Screen:scaleBySize(4) },
                lbl,
            },
        },
    }
end

function EvolutionDialog:buildProgressBar(label_text, current, target, bar_w, bar_h)
    local safe_target = math.max(1, tonumber(target) or 1)
    local safe_cur = math.max(0, tonumber(current) or 0)
    local pct = math.max(0, math.min(1, safe_cur / safe_target))

    return VerticalGroup:new{
        align = "left",
        TextWidget:new{
            text = label_text,
            face = Font:getFace("smallinfofont", 15),
            bold = true,
            fgcolor = Blitbuffer.COLOR_BLACK,
            bgcolor = Blitbuffer.COLOR_WHITE,
            max_width = bar_w,
        },
        VerticalSpan:new{ width = Screen:scaleBySize(4) },
        ProgressWidget:new{
            width = bar_w,
            height = bar_h,
            percentage = pct,
            margin_h = 0,
            margin_v = 0,
            bordersize = Size.border.thin,
            bordercolor = Blitbuffer.COLOR_BLACK,
            bgcolor = Blitbuffer.COLOR_WHITE,
            fillcolor = Blitbuffer.COLOR_BLACK,
        },
    }
end

function EvolutionDialog:buildLayout()
    if self[1] then
        self[1]:free()
        self[1] = nil
    end

    local t = I18n.t
    local lang = self.lang or "es"
    local pet = self.state and self.state.pet or {}
    local info = self.info or {}
    local dialog_w, stage_box_h = UIHelpers.resolveStageBoxDimen(self.target_dimen)

    local inner_pad = Size.padding.default
    local inner_w = dialog_w - inner_pad * 2 - Size.border.window * 2
    local bar_h = Screen:scaleBySize(10)

    local title_bar = TitleBar:new{
        width = dialog_w - Size.border.window * 2,
        title = t(lang, "evo_title"),
        with_bottom_line = true,
        show_parent = self,
        close_callback = function()
            self:closeDialog()
        end,
    }

    local species = pet.species or "cat"
    local cur_stage_label = t(lang, Engine.getStageLabelKey({ alive = true, stage = info.current_stage or pet.stage }))

    local content_col = VerticalGroup:new{ align = "center" }

    if info.is_max then
        local sprite_size = math.min(Screen:scaleBySize(64), math.floor(stage_box_h * 0.18))
        local card_w = math.floor(inner_w * 0.62)
        local stage_card = self:buildStageCard(species, "adult", (pet.name or "") .. " (" .. cur_stage_label .. ")", card_w, sprite_size, false)
        local max_tw = TextWidget:new{
            text = t(lang, "evo_max_badge"),
            face = Font:getFace("cfont", 16),
            bold = true,
            fgcolor = Blitbuffer.COLOR_BLACK,
            bgcolor = Blitbuffer.COLOR_WHITE,
            max_width = inner_w,
        }
        table.insert(content_col, stage_card)
        table.insert(content_col, VerticalSpan:new{ width = Size.padding.small })
        table.insert(content_col, max_tw)
        table.insert(content_col, VerticalSpan:new{ width = Size.padding.small })
        table.insert(content_col, self:buildProgressBar(t(lang, "evo_days_bar", info.age_days or 0, math.max(1, info.age_days or 1)), 1, 1, inner_w, bar_h))
        table.insert(content_col, VerticalSpan:new{ width = Size.padding.small })
        table.insert(content_col, self:buildProgressBar(t(lang, "evo_reading_bar", info.reading_minutes or 0, math.max(1, info.reading_minutes or 1)), 1, 1, inner_w, bar_h))
    else
        local next_stage_label = t(lang, Engine.getStageLabelKey({ alive = true, stage = info.next_stage }))
        local arrow_size = Screen:scaleBySize(24)
        local card_gap = Size.padding.small
        local stage_card_w = math.floor((inner_w - arrow_size - card_gap * 2) / 2)
        local sprite_size = math.min(Screen:scaleBySize(56), math.floor(stage_box_h * 0.16))

        local cur_card = self:buildStageCard(species, info.current_stage, cur_stage_label, stage_card_w, sprite_size, false)
        local next_card = self:buildStageCard(species, info.next_stage, next_stage_label, stage_card_w, sprite_size, true)
        local arrow_img = ImageWidget:new{
            file = self.sprite_dir .. "icon_evolution.png",
            width = arrow_size,
            height = arrow_size,
            alpha = true,
        }

        local stage_row = HorizontalGroup:new{
            align = "center",
            cur_card,
            HorizontalSpan:new{ width = card_gap },
            arrow_img,
            HorizontalSpan:new{ width = card_gap },
            next_card,
        }

        table.insert(content_col, stage_row)
        table.insert(content_col, VerticalSpan:new{ width = Size.padding.default })
        table.insert(content_col, self:buildProgressBar(t(lang, "evo_days_bar", info.age_days or 0, info.min_days or 1), info.age_days, info.min_days, inner_w, bar_h))
        table.insert(content_col, VerticalSpan:new{ width = Size.padding.small })
        table.insert(content_col, self:buildProgressBar(t(lang, "evo_reading_bar", info.reading_minutes or 0, info.min_minutes or 1), info.reading_minutes, info.min_minutes, inner_w, bar_h))
        table.insert(content_col, VerticalSpan:new{ width = Size.padding.small })
        table.insert(content_col, TextWidget:new{
            text = t(lang, "evo_or_divider"),
            face = Font:getFace("smallinfofont", 14),
            bold = true,
            fgcolor = Blitbuffer.COLOR_GRAY_3,
            bgcolor = Blitbuffer.COLOR_WHITE,
        })
        table.insert(content_col, VerticalSpan:new{ width = Size.padding.small })
        table.insert(content_col, self:buildProgressBar(t(lang, "evo_fallback_bar", info.age_days or 0, info.fallback_days or 1), info.age_days, info.fallback_days, inner_w, bar_h))

        if info.blocked_by_sickness then
            table.insert(content_col, VerticalSpan:new{ width = Size.padding.small })
            table.insert(content_col, TextBoxWidget:new{
                text = t(lang, "evo_sick_warning"),
                face = Font:getFace("smallinfofont", 13),
                width = inner_w,
                alignment = "center",
            })
        end
    end

    local title_h = title_bar:getSize().h
    local body_h = math.max(content_col:getSize().h + inner_pad * 2, stage_box_h - title_h - Size.border.window * 2)
    local dialog_h = title_h + body_h + Size.border.window * 2

    local body = CenterContainer:new{
        dimen = Geom:new{ w = dialog_w - Size.border.window * 2, h = body_h },
        content_col,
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

function EvolutionDialog:onTap(_, ges)
    if ges and ges.pos then
        if self.frame and self.frame.dimen and not UIHelpers.pointInDimen(self.frame.dimen, ges.pos) then
            self:closeDialog()
            return true
        end
    end
    return true
end

function EvolutionDialog:closeDialog()
    if not self.is_open then
        return
    end
    self.is_open = false
    UIManager:close(self)
    if self.on_close then
        self.on_close()
    end
end

function EvolutionDialog:onClose()
    self:closeDialog()
    return true
end

function EvolutionDialog:onSuspend()
    if self.is_open then
        self.is_open = false
        UIManager:close(self)
    end
end
EvolutionDialog.onEnterStandby = EvolutionDialog.onSuspend

function EvolutionDialog:onCloseWidget()
    self.is_open = false
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
end

return EvolutionDialog
