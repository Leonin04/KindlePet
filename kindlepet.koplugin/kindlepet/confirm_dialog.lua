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
local Size = require("ui/size")
local TextBoxWidget = require("ui/widget/textboxwidget")
local TextWidget = require("ui/widget/textwidget")
local TitleBar = require("ui/widget/titlebar")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Screen = Device.screen

local UIHelpers = require("kindlepet/ui_helpers")

local ConfirmDialog = InputContainer:extend{
    name = "kindlepet_confirm_dialog",
    title = "",
    text = "",
    ok_text = "OK",
    cancel_text = "Cancel",
    icon_file = nil,
    single_button = false,
    ok_callback = nil,
    cancel_callback = nil,
    target_dimen = nil,
}

function ConfirmDialog:init()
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

function ConfirmDialog:buildButton(label, btn_w, btn_h, is_bold)
    local border = UIHelpers.STYLE.card_border
    local inner_w = math.max(40, btn_w - Size.padding.small * 2 - border * 2)
    local inner_h = math.max(20, btn_h - border * 2)

    local tw = TextWidget:new{
        text = label,
        face = Font:getFace("smallinfofont", 15),
        bold = is_bold,
        fgcolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
        max_width = inner_w,
    }

    return FrameContainer:new{
        width = btn_w,
        height = btn_h,
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        bordersize = border,
        radius = UIHelpers.STYLE.card_radius,
        padding = 0,
        CenterContainer:new{
            dimen = Geom:new{ w = btn_w - border * 2, h = inner_h },
            tw,
        },
    }
end

function ConfirmDialog:buildLayout()
    local dialog_w, stage_box_h = UIHelpers.resolveStageBoxDimen(self.target_dimen)
    local frame_inner_w = dialog_w - UIHelpers.STYLE.window_border * 2
    local body_pad_h = Size.padding.large
    local inner_w = math.max(120, frame_inner_w - body_pad_h * 2)

    local title_bar = TitleBar:new{
        width = frame_inner_w,
        align = "left",
        with_bottom_line = true,
        title = self.title or "",
        title_multilines = true,
        close_callback = function()
            self:onCancel()
        end,
        show_parent = self,
    }

    local text_widget = TextBoxWidget:new{
        text = self.text or "",
        face = Font:getFace("smallinfofont", 16),
        width = inner_w,
        fgcolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
    }

    local is_single = self.single_button or (not self.cancel_text)
    local btn_row
    if is_single then
        local btn_w = math.floor(inner_w * 0.56)
        local btn_h = Screen:scaleBySize(42)
        self.cancel_btn = nil
        self.ok_btn = self:buildButton(self.ok_text or "OK", btn_w, btn_h, true)
        btn_row = HorizontalGroup:new{
            align = "center",
            self.ok_btn,
        }
    else
        local btn_gap = Size.padding.small
        local btn_w = math.floor((inner_w - btn_gap) / 2)
        local btn_h = Screen:scaleBySize(42)

        self.cancel_btn = self:buildButton(self.cancel_text or "Cancel", btn_w, btn_h, false)
        self.ok_btn = self:buildButton(self.ok_text or "OK", btn_w, btn_h, true)

        btn_row = HorizontalGroup:new{
            align = "center",
            self.cancel_btn,
            HorizontalSpan:new{ width = btn_gap },
            self.ok_btn,
        }
    end

    local body_content = VerticalGroup:new{
        align = "center",
        VerticalSpan:new{ width = Size.padding.default },
    }
    if self.icon_file and self.icon_file ~= "" then
        local icon_size = Screen:scaleBySize(46)
        table.insert(body_content, ImageWidget:new{
            file = self.icon_file,
            width = icon_size,
            height = icon_size,
            alpha = true,
        })
        table.insert(body_content, VerticalSpan:new{ width = Size.padding.small })
    end
    table.insert(body_content, text_widget)
    table.insert(body_content, VerticalSpan:new{ width = Size.padding.large })
    table.insert(body_content, btn_row)
    table.insert(body_content, VerticalSpan:new{ width = Size.padding.default })

    local title_h = title_bar:getSize().h
    local body_h = math.max(body_content:getSize().h, stage_box_h - title_h - UIHelpers.STYLE.window_border * 2)
    local dialog_h = title_h + body_h + UIHelpers.STYLE.window_border * 2

    local body = CenterContainer:new{
        dimen = Geom:new{ w = frame_inner_w, h = body_h },
        body_content,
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

function ConfirmDialog:closeWithCallback(cb)
    if not self.is_open then
        return
    end
    self.is_open = false
    UIManager:close(self)
    UIManager:setDirty(nil, "ui")
    if cb then
        cb()
    end
end

function ConfirmDialog:onOk()
    self:closeWithCallback(self.ok_callback)
end

function ConfirmDialog:onCancel()
    if self.single_button and not self.cancel_callback then
        self:closeWithCallback(self.ok_callback)
        return
    end
    self:closeWithCallback(self.cancel_callback)
end

function ConfirmDialog:onTap(_, ges)
    if ges and ges.pos then
        if UIHelpers.pointInDimen(self.ok_btn and self.ok_btn.dimen, ges.pos) then
            self:onOk()
            return true
        end
        if self.cancel_btn and UIHelpers.pointInDimen(self.cancel_btn.dimen, ges.pos) then
            self:onCancel()
            return true
        end
        if self.frame and self.frame.dimen and not UIHelpers.pointInDimen(self.frame.dimen, ges.pos) then
            self:onCancel()
            return true
        end
    end
    return true
end

function ConfirmDialog:onClose()
    self:onCancel()
    return true
end

return ConfirmDialog
