local Blitbuffer = require("ffi/blitbuffer")
local Device = require("device")
local Font = require("ui/font")
local FrameContainer = require("ui/widget/container/framecontainer")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local HorizontalSpan = require("ui/widget/horizontalspan")
local ImageWidget = require("ui/widget/imagewidget")
local InputContainer = require("ui/widget/container/inputcontainer")
local RectSpan = require("ui/widget/rectspan")
local Size = require("ui/size")
local TextWidget = require("ui/widget/textwidget")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Screen = Device.screen
local time = require("ui/time")

local Engine = require("kindlepet/engine")
local UIHelpers = require("kindlepet/ui_helpers")

local GoalPopup = InputContainer:extend{
    name = "kindlepet_goal_popup",
    plugin_dir = "",
    sprite_dir = "",
    state = nil,
    pet = nil,
    title = "",
    subtitle = "",
    streak_text = nil,
    timeout = 5,
    toast = true,
    _timeout_func = nil,
    _shown_at = nil,
}

function GoalPopup:init()
    local sw = Screen:getWidth()
    local sh = Screen:getHeight()
    local margin_x = Screen:scaleBySize(18)
    local margin_y = Screen:scaleBySize(26)
    local icon_size = Screen:scaleBySize(68)

    local pet = self.pet
    local sprite_file = "egg_wiggle.png"
    if pet then
        if pet.stage == "egg" then
            sprite_file = "egg_wiggle.png"
        elseif pet.alive then
            sprite_file = Engine.getSpriteName(pet, "happy_talk")
        else
            sprite_file = Engine.getSpriteName(pet)
        end
    end

    local sprite_dir = (self.sprite_dir and self.sprite_dir ~= "")
        and self.sprite_dir
        or Engine.getSpriteDir(self.plugin_dir, self.state)

    local pet_img = ImageWidget:new{
        file = sprite_dir .. sprite_file,
        width = icon_size,
        height = icon_size,
    }

    local max_text_w = math.max(
        Screen:scaleBySize(120),
        math.floor(sw * 0.72) - icon_size - Size.padding.default * 4
    )

    local text_col = VerticalGroup:new{
        align = "left",
        TextWidget:new{
            text = self.title or "",
            face = Font:getFace("smallinfofont", 16),
            bold = true,
            max_width = max_text_w,
        },
        VerticalSpan:new{ width = Screen:scaleBySize(3) },
        TextWidget:new{
            text = self.subtitle or "",
            face = Font:getFace("x_smallinfofont", 14),
            max_width = max_text_w,
        },
    }

    if self.streak_text and self.streak_text ~= "" then
        table.insert(text_col, VerticalSpan:new{ width = Screen:scaleBySize(2) })
        table.insert(text_col, TextWidget:new{
            text = self.streak_text,
            face = Font:getFace("x_smallinfofont", 13),
            max_width = max_text_w,
        })
    end

    self.frame = FrameContainer:new{
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        bordersize = UIHelpers.STYLE.window_border,
        radius = UIHelpers.STYLE.window_radius,
        padding = Size.padding.default,
        HorizontalGroup:new{
            align = "center",
            pet_img,
            HorizontalSpan:new{ width = Size.padding.default },
            text_col,
        },
    }

    local frame_h = self.frame:getSize().h
    local top_space = math.max(0, sh - frame_h - margin_y)

    self[1] = VerticalGroup:new{
        align = "left",
        RectSpan:new{
            width = sw,
            height = top_space,
        },
        HorizontalGroup:new{
            align = "center",
            HorizontalSpan:new{ width = margin_x },
            self.frame,
        },
    }
end

function GoalPopup:onShow()
    self._shown_at = UIManager:getTime()
    if self.frame and self.frame.dimen then
        UIManager:setDirty(self, function()
            return "ui", self.frame.dimen
        end)
    else
        UIManager:setDirty(self, "ui")
    end
    if self.timeout then
        self._timeout_func = function()
            self._timeout_func = nil
            UIManager:close(self)
        end
        UIManager:scheduleIn(self.timeout, self._timeout_func)
    end
    return true
end

function GoalPopup:canDismissByInput()
    if not self.toast then
        return false
    end
    if not self._shown_at then
        return true
    end
    return (UIManager:getTime() - self._shown_at) >= time.s(0.6)
end

function GoalPopup:onSuspend()
    UIManager:close(self)
end
GoalPopup.onEnterStandby = GoalPopup.onSuspend

function GoalPopup:onKeyPress()
    if self:canDismissByInput() then
        UIManager:close(self)
        return false
    end
end

function GoalPopup:onKeyRepeat()
    if self:canDismissByInput() then
        UIManager:close(self)
        return false
    end
end

function GoalPopup:onGesture()
    if self:canDismissByInput() then
        UIManager:close(self)
        return false
    end
end

function GoalPopup:onIgnoreTouchInput()
    return true
end
GoalPopup.onResume = GoalPopup.onIgnoreTouchInput
GoalPopup.onPhysicalKeyboardDisconnected = GoalPopup.onIgnoreTouchInput
GoalPopup.onInput = GoalPopup.onIgnoreTouchInput

function GoalPopup:onCloseWidget()
    self._shown_at = nil
    if self._timeout_func then
        UIManager:unschedule(self._timeout_func)
        self._timeout_func = nil
    end
    if self.frame and self.frame.dimen then
        UIManager:setDirty(nil, function()
            return "ui", self.frame.dimen
        end)
    end
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
end

return GoalPopup
