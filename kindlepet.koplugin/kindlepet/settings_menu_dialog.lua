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
local Size = require("ui/size")
local TextWidget = require("ui/widget/textwidget")
local TitleBar = require("ui/widget/titlebar")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Screen = Device.screen

local Engine = require("kindlepet/engine")
local UIHelpers = require("kindlepet/ui_helpers")

local SettingsMenuDialog = InputContainer:extend{
    name = "kindlepet_settings_menu",
    plugin_dir = "",
    sprite_dir = "",
    state = nil,
    lang = "es",
    title = "",
    items = nil,
    target_dimen = nil,
    on_cancel = nil,
}

function SettingsMenuDialog:init()
    if not self.sprite_dir or self.sprite_dir == "" then
        self.sprite_dir = Engine.getSpriteDir(self.plugin_dir, self.state)
    end
    self.is_open = true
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

function SettingsMenuDialog:buildOptionCard(item, card_w, card_h, card_pad, icon_size, font_size)
    local border = UIHelpers.STYLE.card_border
    local gap = Size.padding.default
    local inner_w = math.max(80, card_w - card_pad * 2 - border * 2)
    local inner_h = math.max(icon_size, card_h - card_pad * 2 - border * 2)
    local text_w = math.max(80, inner_w - icon_size - gap)

    local icon_img = ImageWidget:new{
        file = self.sprite_dir .. item.icon,
        width = icon_size,
        height = icon_size,
        alpha = true,
    }
    local title_tw = TextWidget:new{
        text = item.text,
        face = Font:getFace("smallinfofont", font_size),
        bold = true,
        fgcolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
        max_width = text_w,
    }

    local row = HorizontalGroup:new{
        align = "center",
        icon_img,
        HorizontalSpan:new{ width = gap },
        LeftContainer:new{
            dimen = Geom:new{ w = text_w, h = inner_h },
            title_tw,
        },
    }

    local card = FrameContainer:new{
        width = card_w,
        height = card_h,
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        bordersize = border,
        radius = UIHelpers.STYLE.card_radius,
        padding = card_pad,
        LeftContainer:new{
            dimen = Geom:new{ w = inner_w, h = inner_h },
            row,
        },
    }

    table.insert(self.card_targets, {
        widget = card,
        callback = item.callback,
    })

    return card
end

function SettingsMenuDialog:buildLayout()
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
    self.card_targets = {}

    local dialog_w, stage_box_h = UIHelpers.resolveStageBoxDimen(self.target_dimen)

    local title_bar = TitleBar:new{
        width = dialog_w - Size.border.window * 2,
        title = self.title,
        with_bottom_line = true,
        show_parent = self,
        close_callback = function()
            self:cancelDialog()
        end,
    }

    local title_h = title_bar:getSize().h
    local inner_pad = Size.padding.small
    local card_w = dialog_w - inner_pad * 2 - Size.border.window * 2
    local item_count = math.max(1, #(self.items or {}))
    local item_gap = (item_count >= 6) and Screen:scaleBySize(4) or Screen:scaleBySize(6)
    local body_h = math.max(
        item_count * Screen:scaleBySize(34) + item_gap * math.max(0, item_count - 1) + inner_pad * 2,
        stage_box_h - title_h - Size.border.window * 2
    )
    local avail_h = body_h - inner_pad * 2 - item_gap * math.max(0, item_count - 1)
    local card_h = math.max(Screen:scaleBySize(32), math.floor(avail_h / item_count))
    local card_pad = (card_h >= Screen:scaleBySize(46)) and Size.padding.default or Size.padding.small
    local max_icon = math.max(Screen:scaleBySize(22), card_h - card_pad * 2 - Size.border.button * 2)
    local icon_size = math.min(Screen:scaleBySize(36), max_icon)
    local font_size = (card_h >= Screen:scaleBySize(50)) and 18 or ((card_h >= Screen:scaleBySize(38)) and 16 or 15)

    local cards_col = VerticalGroup:new{ align = "center" }
    for idx, item in ipairs(self.items or {}) do
        if idx > 1 then
            table.insert(cards_col, VerticalSpan:new{ width = item_gap })
        end
        table.insert(cards_col, self:buildOptionCard(item, card_w, card_h, card_pad, icon_size, font_size))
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

function SettingsMenuDialog:onTap(_, ges)
    if ges and ges.pos then
        if self.frame and self.frame.dimen and not UIHelpers.pointInDimen(self.frame.dimen, ges.pos) then
            self:cancelDialog()
            return true
        end
        for _, target in ipairs(self.card_targets) do
            if UIHelpers.pointInDimen(target.widget and target.widget.dimen, ges.pos) then
                local cb = target.callback
                self:closeOnly()
                if cb then
                    UIManager:nextTick(cb)
                end
                return true
            end
        end
    end
    return true
end

function SettingsMenuDialog:closeOnly()
    if not self.is_open then
        return
    end
    self.is_open = false
    UIManager:close(self)
end

function SettingsMenuDialog:cancelDialog()
    if not self.is_open then
        return
    end
    self:closeOnly()
    if self.on_cancel then
        self.on_cancel()
    end
end

function SettingsMenuDialog:onClose()
    self:cancelDialog()
    return true
end

function SettingsMenuDialog:onSuspend()
    if self.is_open then
        self.is_open = false
        UIManager:close(self)
    end
end
SettingsMenuDialog.onEnterStandby = SettingsMenuDialog.onSuspend

function SettingsMenuDialog:onCloseWidget()
    self.is_open = false
    self.card_targets = {}
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
end

return SettingsMenuDialog
