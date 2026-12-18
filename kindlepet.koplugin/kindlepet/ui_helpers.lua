local Blitbuffer = require("ffi/blitbuffer")
local CenterContainer = require("ui/widget/container/centercontainer")
local Device = require("device")
local Font = require("ui/font")
local FrameContainer = require("ui/widget/container/framecontainer")
local Geom = require("ui/geometry")
local Size = require("ui/size")
local TextWidget = require("ui/widget/textwidget")
local Screen = Device.screen

local UIHelpers = {}

UIHelpers.STYLE = {
    window_border = Size.border.window,
    window_radius = Size.radius.window,
    card_border = Size.border.button,
    card_border_disabled = Size.border.thin,
    card_border_highlight = Size.border.thick,
    card_radius = Size.radius.default,
}

--- Check whether touch coordinates `pos` fall within widget bounds `d`.
function UIHelpers.pointInDimen(d, pos)
    if not d or not pos then
        return false
    end
    return d.x and d.y and d.w and d.h
        and pos.x >= d.x and pos.x <= d.x + d.w
        and pos.y >= d.y and pos.y <= d.y + d.h
end

--- Map a 0-100 percentage stat value to a discrete 0-10 circular meter level.
function UIHelpers.statToLevel(val)
    local clamped = math.max(0, math.min(100, tonumber(val) or 0))
    if clamped <= 0 then
        return 0
    end
    return math.max(1, math.min(10, math.floor((clamped + 5) / 10)))
end

--- Resolve `(dialog_w, stage_box_h)` matching `PetScreen.stage_inner_box`.
function UIHelpers.resolveStageBoxDimen(td)
    local sw = Screen:getWidth()
    local sh = Screen:getHeight()
    local pad_h = math.floor(sw * 0.05)
    local dialog_w = (td and td.w and td.w > 0) and td.w or (sw - pad_h * 2)
    local pet_sprite_size = math.floor(math.min(sw * 0.56, sh * 0.34))
    local badge_size = Screen:scaleBySize(34)
    local fallback_box_h = badge_size
        + Size.padding.small
        + pet_sprite_size
        + Size.padding.small
        + badge_size
        + Size.padding.default * 2
        + Size.border.window * 2
    local stage_box_h = (td and td.h and td.h > 0) and td.h or fallback_box_h
    return dialog_w, stage_box_h
end

--- Wrap `frame` so it aligns exactly over `td` (or centers on screen if `td` is absent).
function UIHelpers.positionInStageBox(frame, td, dialog_w, dialog_h)
    local sw = Screen:getWidth()
    local sh = Screen:getHeight()
    if td and td.x ~= nil and td.y ~= nil then
        return FrameContainer:new{
            width = sw,
            height = sh,
            bordersize = 0,
            margin = 0,
            padding_top = math.max(0, td.y),
            padding_left = math.max(0, td.x),
            padding_right = math.max(0, sw - td.x - dialog_w),
            padding_bottom = math.max(0, sh - td.y - dialog_h),
            frame,
        }
    end
    return CenterContainer:new{
        dimen = Geom:new{ w = sw, h = sh },
        frame,
    }
end

--- Build an ▲/▼ pagination button and register it in `nav_targets` when enabled.
function UIHelpers.buildNavButton(label, enabled, delta, btn_w, btn_h, nav_targets)
    local border_col = enabled and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_GRAY_9
    local fg_col = enabled and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_GRAY_7
    local bg_col = enabled and Blitbuffer.COLOR_WHITE or Blitbuffer.COLOR_GRAY_E
    local border = UIHelpers.STYLE.card_border

    local btn = FrameContainer:new{
        width = btn_w,
        height = btn_h,
        background = bg_col,
        color = border_col,
        bordersize = border,
        radius = UIHelpers.STYLE.card_radius,
        padding = 0,
        CenterContainer:new{
            dimen = Geom:new{ w = btn_w - border * 2, h = btn_h - border * 2 },
            TextWidget:new{
                text = label,
                face = Font:getFace("cfont", 16),
                bold = enabled,
                fgcolor = fg_col,
                bgcolor = bg_col,
            },
        },
    }

    if enabled and nav_targets then
        table.insert(nav_targets, {
            widget = btn,
            delta = delta,
        })
    end

    return btn
end

return UIHelpers
