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
local LeftContainer = require("ui/widget/container/leftcontainer")
local RightContainer = require("ui/widget/container/rightcontainer")
local Size = require("ui/size")
local TextWidget = require("ui/widget/textwidget")
local TitleBar = require("ui/widget/titlebar")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Screen = Device.screen

local Engine = require("kindlepet/engine")
local I18n = require("kindlepet/i18n")
local UIHelpers = require("kindlepet/ui_helpers")

local MoodMenuDialog = InputContainer:extend{
    name = "kindlepet_mood_menu",
    plugin_dir = "",
    sprite_dir = "",
    state = nil,
    lang = "es",
    target_dimen = nil,
    on_select = nil,
    on_cancel = nil,
}

local MENU_ITEMS = {
    {
        id = "cups",
        sprite = "menu_cups.png",
        title_key = "mood_menu_cups",
        sub_key = "mood_menu_cups_sub",
    },
    {
        id = "rps",
        sprite = "menu_rps.png",
        title_key = "mood_menu_rps",
        sub_key = "mood_menu_rps_sub",
    },
    {
        id = "pet",
        sprite = "menu_pet.png",
        title_key = "mood_menu_pet",
        sub_key = "mood_menu_pet_sub",
    },
}

function MoodMenuDialog:init()
    if not self.sprite_dir or self.sprite_dir == "" then
        self.sprite_dir = Engine.getSpriteDir(self.plugin_dir, self.state)
    end
    self.is_open = true
    self.covers_fullscreen = false
    self.card_targets = {}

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

function MoodMenuDialog:buildOptionCard(item, card_w, card_h, now)
    local t = I18n.t
    local lang = self.lang or "es"
    local pad = Size.padding.default
    local cd_min = (item.id == "pet")
        and Engine.getPetCooldownMinutes(self.state, now)
        or Engine.getGameCooldownMinutes(self.state, item.id, now)
    local available = (cd_min <= 0)

    local border = available and UIHelpers.STYLE.card_border or UIHelpers.STYLE.card_border_disabled
    local inner_w = math.max(100, card_w - pad * 2 - border * 2)
    local inner_h = math.max(Screen:scaleBySize(36), card_h - pad * 2 - border * 2)
    local icon_size = math.min(Screen:scaleBySize(48), math.max(Screen:scaleBySize(32), inner_h))
    local gap = Size.padding.default

    local card_bg = available and Blitbuffer.COLOR_WHITE or Blitbuffer.COLOR_GRAY_E
    local border_col = available and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_GRAY_9
    local title_fg = available and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_GRAY_7
    local sub_fg = available and Blitbuffer.COLOR_GRAY_3 or Blitbuffer.COLOR_GRAY_7
    local sprite_file = available and item.sprite or item.sprite:gsub("%.png$", "_dim.png")

    local cd_tw = nil
    local cd_w = 0
    if not available then
        cd_tw = TextWidget:new{
            text = t(lang, "cooldown_remaining_short", cd_min),
            face = Font:getFace("smallinfofont", 15),
            bold = true,
            fgcolor = Blitbuffer.COLOR_GRAY_3,
            bgcolor = card_bg,
        }
        cd_w = cd_tw:getSize().w + gap
    end

    local text_w = math.max(100, inner_w - icon_size - gap - cd_w)

    local icon_img = ImageWidget:new{
        file = self.sprite_dir .. sprite_file,
        width = icon_size,
        height = icon_size,
        alpha = true,
    }

    local title_tw = TextWidget:new{
        text = t(lang, item.title_key),
        face = Font:getFace("cfont", 18),
        bold = available,
        fgcolor = title_fg,
        bgcolor = card_bg,
        max_width = text_w,
    }

    local sub_tw = TextWidget:new{
        text = t(lang, item.sub_key),
        face = Font:getFace("smallinfofont", 14),
        fgcolor = sub_fg,
        bgcolor = card_bg,
        max_width = text_w,
    }

    local text_col = VerticalGroup:new{
        align = "left",
        title_tw,
        VerticalSpan:new{ width = Screen:scaleBySize(3) },
        sub_tw,
    }

    local row = HorizontalGroup:new{
        align = "center",
        icon_img,
        HorizontalSpan:new{ width = gap },
        LeftContainer:new{
            dimen = Geom:new{ w = text_w, h = inner_h },
            text_col,
        },
    }
    if cd_tw then
        table.insert(row, HorizontalSpan:new{ width = gap })
        table.insert(row, RightContainer:new{
            dimen = Geom:new{ w = cd_w - gap, h = inner_h },
            cd_tw,
        })
    end

    local card = FrameContainer:new{
        width = card_w,
        height = card_h,
        background = card_bg,
        color = border_col,
        bordersize = border,
        radius = UIHelpers.STYLE.card_radius,
        padding = pad,
        LeftContainer:new{
            dimen = Geom:new{ w = inner_w, h = inner_h },
            row,
        },
    }

    if available then
        table.insert(self.card_targets, {
            widget = card,
            action_id = item.id,
        })
    end

    return card
end

function MoodMenuDialog:buildLayout()
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
    self.card_targets = {}

    local t = I18n.t
    local lang = self.lang or "es"
    local now = os.time()
    local dialog_w, stage_box_h = UIHelpers.resolveStageBoxDimen(self.target_dimen)

    local title_bar = TitleBar:new{
        width = dialog_w - Size.border.window * 2,
        title = t(lang, "mood_menu_title"),
        with_bottom_line = true,
        show_parent = self,
        close_callback = function()
            self:cancelDialog()
        end,
    }

    local title_h = title_bar:getSize().h
    local inner_pad = Size.padding.default
    local item_gap = Size.padding.small
    local item_count = #MENU_ITEMS
    local body_h = math.max(
        Screen:scaleBySize(220),
        stage_box_h - title_h - Size.border.window * 2
    )
    local avail_h = body_h - inner_pad * 2 - item_gap * (item_count - 1)
    local card_h = math.max(Screen:scaleBySize(64), math.floor(avail_h / item_count))
    local card_w = dialog_w - inner_pad * 2 - Size.border.window * 2

    local cards_col = VerticalGroup:new{ align = "center" }
    for idx, item in ipairs(MENU_ITEMS) do
        if idx > 1 then
            table.insert(cards_col, VerticalSpan:new{ width = item_gap })
        end
        table.insert(cards_col, self:buildOptionCard(item, card_w, card_h, now))
    end

    local dialog_h = title_h + body_h + Size.border.window * 2

    local body = CenterContainer:new{
        dimen = Geom:new{ w = dialog_w - Size.border.window * 2, h = body_h },
        cards_col,
    }

    self.frame = FrameContainer:new{
        width = dialog_w,
        height = dialog_h,
        background = Blitbuffer.COLOR_WHITE,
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

function MoodMenuDialog:onTap(_, ges)
    if ges and ges.pos then
        for _, target in ipairs(self.card_targets) do
            if UIHelpers.pointInDimen(target.widget and target.widget.dimen, ges.pos) then
                local action_id = target.action_id
                self:closeOnly()
                if self.on_select then
                    self.on_select(action_id)
                end
                return true
            end
        end
        if self.frame and self.frame.dimen and not UIHelpers.pointInDimen(self.frame.dimen, ges.pos) then
            self:cancelDialog()
            return true
        end
    end
    return true
end

function MoodMenuDialog:closeOnly()
    if not self.is_open then
        return
    end
    self.is_open = false
    UIManager:close(self)
end

function MoodMenuDialog:cancelDialog()
    if not self.is_open then
        return
    end
    self:closeOnly()
    if self.on_cancel then
        self.on_cancel()
    end
end

function MoodMenuDialog:onClose()
    self:cancelDialog()
    return true
end

function MoodMenuDialog:onSuspend()
    if self.is_open then
        self.is_open = false
        UIManager:close(self)
    end
end
MoodMenuDialog.onEnterStandby = MoodMenuDialog.onSuspend

function MoodMenuDialog:onCloseWidget()
    self.is_open = false
    self.card_targets = {}
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
end

return MoodMenuDialog
