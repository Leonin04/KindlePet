local Blitbuffer = require("ffi/blitbuffer")
local CenterContainer = require("ui/widget/container/centercontainer")
local Device = require("device")
local Font = require("ui/font")
local FrameContainer = require("ui/widget/container/framecontainer")
local Geom = require("ui/geometry")
local GestureRange = require("ui/gesturerange")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local HorizontalSpan = require("ui/widget/horizontalspan")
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

local GoalPickerDialog = InputContainer:extend{
    name = "kindlepet_goal_picker",
    title = "",
    info_text = "",
    value = 30,
    value_min = 5,
    value_max = 240,
    ok_text = "OK",
    cancel_text = "Cancel",
    target_dimen = nil,
    on_confirm = nil,
    on_cancel = nil,
}

function GoalPickerDialog:init()
    self.is_open = true
    self.value = self:clampValue(self.value)
    self.step_targets = {}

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

function GoalPickerDialog:clampValue(val)
    local v = math.floor(tonumber(val) or self.value_min)
    return math.max(self.value_min, math.min(self.value_max, v))
end

function GoalPickerDialog:buildRectButton(label, btn_w, btn_h, is_bold, enabled)
    local active = (enabled ~= false)
    local border = active and UIHelpers.STYLE.card_border or UIHelpers.STYLE.card_border_disabled
    local bg = active and Blitbuffer.COLOR_WHITE or Blitbuffer.COLOR_GRAY_E
    local border_col = active and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_GRAY_9
    local fg = active and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_GRAY_7
    local inner_w = math.max(24, btn_w - Size.padding.tiny * 2 - border * 2)
    local inner_h = math.max(20, btn_h - border * 2)

    local tw = TextWidget:new{
        text = label,
        face = Font:getFace("smallinfofont", 15),
        bold = is_bold and active,
        fgcolor = fg,
        bgcolor = bg,
        max_width = inner_w,
    }

    return FrameContainer:new{
        width = btn_w,
        height = btn_h,
        background = bg,
        color = border_col,
        bordersize = border,
        radius = UIHelpers.STYLE.card_radius,
        padding = 0,
        CenterContainer:new{
            dimen = Geom:new{ w = btn_w - border * 2, h = inner_h },
            tw,
        },
    }
end

function GoalPickerDialog:buildStepButton(delta, btn_w, btn_h, enabled)
    local label = (delta > 0) and ("+" .. tostring(delta)) or tostring(delta)
    local btn = self:buildRectButton(label, btn_w, btn_h, true, enabled)
    if enabled then
        table.insert(self.step_targets, {
            widget = btn,
            delta = delta,
        })
    end
    return btn
end

function GoalPickerDialog:buildLayout()
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
    self.step_targets = {}

    local dialog_w, stage_box_h = UIHelpers.resolveStageBoxDimen(self.target_dimen)
    local frame_inner_w = dialog_w - UIHelpers.STYLE.window_border * 2
    local body_pad_h = Size.padding.large
    local inner_w = math.max(180, frame_inner_w - body_pad_h * 2)

    local title_bar = TitleBar:new{
        width = frame_inner_w,
        align = "left",
        with_bottom_line = true,
        title = self.title or "",
        title_multilines = true,
        close_callback = function()
            self:cancelDialog()
        end,
        show_parent = self,
    }

    local info_tw = TextBoxWidget:new{
        text = self.info_text or "",
        face = Font:getFace("smallinfofont", 15),
        width = inner_w,
        alignment = "center",
        fgcolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
    }

    local step_gap = Size.padding.small
    local val_w = math.max(Screen:scaleBySize(92), math.floor(inner_w * 0.28))
    local step_btn_w = math.max(Screen:scaleBySize(38), math.floor((inner_w - val_w - step_gap * 4) / 4))
    local step_h = Screen:scaleBySize(44)
    local can_sub = (self.value > self.value_min)
    local can_add = (self.value < self.value_max)

    local val_border = UIHelpers.STYLE.card_border
    local val_box = FrameContainer:new{
        width = val_w,
        height = step_h,
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        bordersize = val_border,
        radius = UIHelpers.STYLE.card_radius,
        padding = 0,
        CenterContainer:new{
            dimen = Geom:new{ w = val_w - val_border * 2, h = step_h - val_border * 2 },
            TextWidget:new{
                text = string.format("%d min", self.value),
                face = Font:getFace("cfont", 19),
                bold = true,
                fgcolor = Blitbuffer.COLOR_BLACK,
                bgcolor = Blitbuffer.COLOR_WHITE,
                max_width = val_w - Size.padding.small * 2 - val_border * 2,
            },
        },
    }

    local stepper_row = HorizontalGroup:new{
        align = "center",
        self:buildStepButton(-15, step_btn_w, step_h, can_sub),
        HorizontalSpan:new{ width = step_gap },
        self:buildStepButton(-5, step_btn_w, step_h, can_sub),
        HorizontalSpan:new{ width = step_gap },
        val_box,
        HorizontalSpan:new{ width = step_gap },
        self:buildStepButton(5, step_btn_w, step_h, can_add),
        HorizontalSpan:new{ width = step_gap },
        self:buildStepButton(15, step_btn_w, step_h, can_add),
    }

    local btn_gap = Size.padding.small
    local btn_w = math.floor((inner_w - btn_gap) / 2)
    local btn_h = Screen:scaleBySize(42)
    self.cancel_btn = self:buildRectButton(self.cancel_text or "Cancel", btn_w, btn_h, false, true)
    self.ok_btn = self:buildRectButton(self.ok_text or "OK", btn_w, btn_h, true, true)

    local btn_row = HorizontalGroup:new{
        align = "center",
        self.cancel_btn,
        HorizontalSpan:new{ width = btn_gap },
        self.ok_btn,
    }

    local body_content = VerticalGroup:new{
        align = "center",
        VerticalSpan:new{ width = Size.padding.default },
        info_tw,
        VerticalSpan:new{ width = Size.padding.large },
        stepper_row,
        VerticalSpan:new{ width = Size.padding.large },
        btn_row,
        VerticalSpan:new{ width = Size.padding.default },
    }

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

function GoalPickerDialog:adjustValue(delta)
    local next_val = self:clampValue(self.value + delta)
    if next_val == self.value then
        return
    end
    self.value = next_val
    self:buildLayout()
    UIManager:setDirty(self, "ui")
end

function GoalPickerDialog:closeWithCallback(cb, pass_value)
    if not self.is_open then
        return
    end
    self.is_open = false
    UIManager:close(self)
    UIManager:setDirty(nil, "ui")
    if cb then
        if pass_value then
            cb(self.value)
        else
            cb()
        end
    end
end

function GoalPickerDialog:confirmDialog()
    self:closeWithCallback(self.on_confirm, true)
end

function GoalPickerDialog:cancelDialog()
    self:closeWithCallback(self.on_cancel, false)
end

function GoalPickerDialog:onTap(_, ges)
    if ges and ges.pos then
        if self.frame and self.frame.dimen and not UIHelpers.pointInDimen(self.frame.dimen, ges.pos) then
            self:cancelDialog()
            return true
        end
        for _, target in ipairs(self.step_targets) do
            if UIHelpers.pointInDimen(target.widget and target.widget.dimen, ges.pos) then
                self:adjustValue(target.delta)
                return true
            end
        end
        if UIHelpers.pointInDimen(self.ok_btn and self.ok_btn.dimen, ges.pos) then
            self:confirmDialog()
            return true
        end
        if UIHelpers.pointInDimen(self.cancel_btn and self.cancel_btn.dimen, ges.pos) then
            self:cancelDialog()
            return true
        end
    end
    return true
end

function GoalPickerDialog:onClose()
    self:cancelDialog()
    return true
end

return GoalPickerDialog
