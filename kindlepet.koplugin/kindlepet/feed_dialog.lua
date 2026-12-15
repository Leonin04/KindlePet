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
local TextWidget = require("ui/widget/textwidget")
local TitleBar = require("ui/widget/titlebar")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Screen = Device.screen

local Engine = require("kindlepet/engine")
local I18n = require("kindlepet/i18n")

local FeedDialog = InputContainer:extend{
    name = "kindlepet_feed_dialog",
    plugin_dir = "",
    sprite_dir = "",
    state = nil,
    lang = "es",
    hint_text = nil,
    on_select = nil,
    on_cancel = nil,
}

local function pointInDimen(d, pos)
    if not d or not pos then
        return false
    end
    return d.x and d.y and d.w and d.h
        and pos.x >= d.x and pos.x <= d.x + d.w
        and pos.y >= d.y and pos.y <= d.y + d.h
end

function FeedDialog:init()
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

function FeedDialog:buildCardContent(food, qty, card_inner_w)
    local t = I18n.t
    local lang = self.lang or "es"
    local available = qty > 0
    local icon_size = Screen:scaleBySize(36)

    local card_bg = available and Blitbuffer.COLOR_WHITE or Blitbuffer.COLOR_GRAY_E
    local title_fg = available and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_GRAY_7
    local sub_fg = available and Blitbuffer.COLOR_GRAY_3 or Blitbuffer.COLOR_GRAY_7

    local qty_tw = TextWidget:new{
        text = t(lang, "feed_card_qty", qty),
        face = Font:getFace("tfont", 16),
        bold = available,
        fgcolor = title_fg,
        bgcolor = card_bg,
    }

    local sprite_file = available and food.sprite or food.sprite:gsub("%.png$", "_dim.png")

    local top_row = HorizontalGroup:new{
        align = "center",
        ImageWidget:new{
            file = self.sprite_dir .. sprite_file,
            width = icon_size,
            height = icon_size,
            alpha = true,
        },
        HorizontalSpan:new{ width = Size.padding.small },
        qty_tw,
    }

    local name_tw = TextWidget:new{
        text = t(lang, food.name_key),
        face = Font:getFace("smallinfofont", 15),
        bold = available,
        fgcolor = title_fg,
        bgcolor = card_bg,
        max_width = card_inner_w,
    }

    local stats_str
    if food.restores_streak then
        stats_str = t(lang, "feed_card_streak_restore")
    else
        stats_str = t(lang, "feed_card_hunger", food.hunger) .. " • " .. t(lang, "feed_card_mood", food.happiness)
        if food.hygiene and food.hygiene > 0 then
            stats_str = stats_str .. " • " .. t(lang, "feed_card_hygiene", food.hygiene)
        end
    end
    local stats_tw = TextWidget:new{
        text = stats_str,
        face = Font:getFace("x_smallinfofont", 12),
        fgcolor = sub_fg,
        bgcolor = card_bg,
        max_width = card_inner_w,
    }

    return VerticalGroup:new{
        align = "center",
        top_row,
        VerticalSpan:new{ width = Screen:scaleBySize(3) },
        name_tw,
        VerticalSpan:new{ width = Screen:scaleBySize(2) },
        stats_tw,
    }
end

function FeedDialog:wrapFoodCard(food, qty, inner_col, card_w, max_card_h)
    local available = qty > 0
    local pad = Size.padding.small
    local border = available and Size.border.button or Size.border.thin
    local card_inner_w = math.max(80, card_w - pad * 2 - border * 2)
    local card_inner_h = math.max(inner_col:getSize().h, max_card_h - pad * 2 - border * 2)

    local card_bg = available and Blitbuffer.COLOR_WHITE or Blitbuffer.COLOR_GRAY_E
    local border_color = available and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_GRAY_9

    local card = FrameContainer:new{
        width = card_w,
        height = card_inner_h + pad * 2 + border * 2,
        background = card_bg,
        color = border_color,
        bordersize = border,
        radius = Size.radius.default,
        padding = pad,
        CenterContainer:new{
            dimen = Geom:new{ w = card_inner_w, h = card_inner_h },
            inner_col,
        },
    }

    if available then
        table.insert(self.card_targets, {
            widget = card,
            food_id = food.id,
        })
    end
    return card
end

function FeedDialog:buildLayout()
    local t = I18n.t
    local lang = self.lang or "es"
    local sw = Screen:getWidth()
    local sh = Screen:getHeight()
    local dialog_w = math.floor(math.min(sw * 0.92, Screen:scaleBySize(520)))
    local inner_pad = Size.padding.default
    local inner_w = dialog_w - inner_pad * 2 - Size.border.window * 2
    local col_gap = Size.padding.small
    local card_w = math.floor((inner_w - col_gap) / 2)
    local max_inner_w = math.max(80, card_w - Size.padding.small * 2 - Size.border.button * 2)

    local title_bar = TitleBar:new{
        width = dialog_w - Size.border.window * 2,
        title = t(lang, "feed_title"),
        with_bottom_line = true,
        show_parent = self,
        close_callback = function()
            self:closeDialog()
        end,
    }

    local pet_name = (self.state and self.state.pet and self.state.pet.name) or "KindlePet"
    local hint_str = self.hint_text or t(lang, "feed_card_hint", pet_name)
    local hint_tw = TextWidget:new{
        text = hint_str,
        face = Font:getFace("x_smallinfofont", 14),
        max_width = inner_w,
    }

    -- Pass 1: build inner card contents and measure tallest column so sprites never overflow
    local prepared = {}
    local max_inner_h = Screen:scaleBySize(64)
    local inv = (self.state and self.state.inventory) or {}
    for _, fid in ipairs(Engine.FOOD_ORDER) do
        local qty = inv[fid] or 0
        local food = Engine.FOODS[fid]
        if food then
            local inner_col = self:buildCardContent(food, qty, max_inner_w)
            local h = inner_col:getSize().h
            if h > max_inner_h then
                max_inner_h = h
            end
            table.insert(prepared, { food = food, qty = qty, inner_col = inner_col })
        end
    end

    local max_card_h = max_inner_h + Screen:scaleBySize(8) + Size.padding.small * 2 + Size.border.button * 2

    -- Pass 2: wrap every food in a uniform-height card
    local cards = {}
    for _, item in ipairs(prepared) do
        table.insert(cards, self:wrapFoodCard(item.food, item.qty, item.inner_col, card_w, max_card_h))
    end

    local grid_col = VerticalGroup:new{ align = "center" }
    local idx = 1
    while idx <= #cards do
        local row = HorizontalGroup:new{ align = "center" }
        table.insert(row, cards[idx])
        table.insert(row, HorizontalSpan:new{ width = col_gap })
        if cards[idx + 1] then
            table.insert(row, cards[idx + 1])
        else
            table.insert(row, HorizontalSpan:new{ width = card_w })
        end
        table.insert(grid_col, row)
        if idx + 2 <= #cards then
            table.insert(grid_col, VerticalSpan:new{ width = col_gap })
        end
        idx = idx + 2
    end

    local body = FrameContainer:new{
        bordersize = 0,
        margin = 0,
        padding = inner_pad,
        VerticalGroup:new{
            align = "center",
            hint_tw,
            VerticalSpan:new{ width = Size.padding.small },
            grid_col,
        },
    }

    self.frame = FrameContainer:new{
        width = dialog_w,
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        bordersize = Size.border.window,
        radius = Size.radius.window,
        padding = 0,
        VerticalGroup:new{
            align = "center",
            title_bar,
            body,
        },
    }

    self[1] = CenterContainer:new{
        dimen = Geom:new{ w = sw, h = sh },
        self.frame,
    }
    self.dimen = self[1].dimen
end

function FeedDialog:onTap(_, ges)
    if ges and ges.pos then
        if self.frame and self.frame.dimen and not pointInDimen(self.frame.dimen, ges.pos) then
            self:closeDialog()
            return true
        end
        for _, entry in ipairs(self.card_targets) do
            if pointInDimen(entry.widget and entry.widget.dimen, ges.pos) then
                self:selectFood(entry.food_id)
                return true
            end
        end
    end
    return true
end

function FeedDialog:selectFood(food_id)
    if not self.is_open then
        return
    end
    self.is_open = false
    UIManager:close(self)
    if self.on_select then
        self.on_select(food_id)
    end
end

function FeedDialog:closeDialog()
    if not self.is_open then
        return
    end
    self.is_open = false
    UIManager:close(self)
    if self.on_cancel then
        self.on_cancel()
    end
end

function FeedDialog:onClose()
    self:closeDialog()
    return true
end

function FeedDialog:onSuspend()
    if self.is_open then
        self.is_open = false
        UIManager:close(self)
    end
end
FeedDialog.onEnterStandby = FeedDialog.onSuspend

function FeedDialog:onCloseWidget()
    self.is_open = false
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
end

return FeedDialog
