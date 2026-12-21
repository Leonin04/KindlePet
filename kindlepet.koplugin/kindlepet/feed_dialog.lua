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
local UIHelpers = require("kindlepet/ui_helpers")

local ITEMS_PER_PAGE = 4

local FeedDialog = InputContainer:extend{
    name = "kindlepet_feed_dialog",
    plugin_dir = "",
    sprite_dir = "",
    state = nil,
    lang = "es",
    target_dimen = nil,
    on_select = nil,
    on_cancel = nil,
}

function FeedDialog:init()
    if not self.sprite_dir or self.sprite_dir == "" then
        self.sprite_dir = Engine.getSpriteDir(self.plugin_dir, self.state)
    end
    self.is_open = true
    self.page = 1
    self.card_targets = {}
    self.nav_targets = {}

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
    local icon_size = Screen:scaleBySize(34)

    local card_bg = available and Blitbuffer.COLOR_WHITE or Blitbuffer.COLOR_GRAY_E
    local title_fg = available and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_GRAY_7
    local sub_fg = available and Blitbuffer.COLOR_GRAY_3 or Blitbuffer.COLOR_GRAY_7

    local qty_tw = TextWidget:new{
        text = t(lang, "feed_card_qty", qty),
        face = Font:getFace("tfont", 15),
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
        face = Font:getFace("smallinfofont", 14),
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

function FeedDialog:wrapFoodCard(food, qty, inner_col, card_w, card_h)
    local available = qty > 0
    local pad = Size.padding.small
    local border = available and UIHelpers.STYLE.card_border or UIHelpers.STYLE.card_border_disabled
    local card_inner_w = math.max(80, card_w - pad * 2 - border * 2)
    local card_inner_h = math.max(inner_col:getSize().h, card_h - pad * 2 - border * 2)

    local card_bg = available and Blitbuffer.COLOR_WHITE or Blitbuffer.COLOR_GRAY_E
    local border_color = available and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_GRAY_9

    local card = FrameContainer:new{
        width = card_w,
        height = card_inner_h + pad * 2 + border * 2,
        background = card_bg,
        color = border_color,
        bordersize = border,
        radius = UIHelpers.STYLE.card_radius,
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
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
    self.card_targets = {}
    self.nav_targets = {}

    local t = I18n.t
    local lang = self.lang or "es"
    local dialog_w, stage_box_h = UIHelpers.resolveStageBoxDimen(self.target_dimen)
    local inner_pad = Size.padding.small
    local frame_inner_w = dialog_w - Size.border.window * 2
    local inner_w = frame_inner_w - inner_pad * 2
    local col_gap = Size.padding.small
    local card_w = math.floor((inner_w - col_gap) / 2)
    local max_inner_w = math.max(80, card_w - Size.padding.small * 2 - Size.border.button * 2)

    local title_bar = TitleBar:new{
        width = frame_inner_w,
        title = t(lang, "feed_title"),
        with_bottom_line = true,
        show_parent = self,
        close_callback = function()
            self:closeDialog()
        end,
    }

    local title_h = title_bar:getSize().h
    local body_h = math.max(Screen:scaleBySize(220), stage_box_h - title_h - Size.border.window * 2)

    local hint_tw = nil
    local hint_h = 0
    if Engine.getTotalFoodCount(self.state) <= 0 then
        hint_tw = TextWidget:new{
            text = t(lang, "feed_pantry_hint"),
            face = Font:getFace("x_smallinfofont", 13),
            fgcolor = Blitbuffer.COLOR_GRAY_3,
            bgcolor = Blitbuffer.COLOR_WHITE,
            max_width = inner_w,
        }
        hint_h = hint_tw:getSize().h + Size.padding.small
    end

    local food_list = Engine.FOOD_ORDER
    local total_pages = math.max(1, math.ceil(#food_list / ITEMS_PER_PAGE))
    if self.page < 1 then
        self.page = 1
    elseif self.page > total_pages then
        self.page = total_pages
    end

    local start_idx = (self.page - 1) * ITEMS_PER_PAGE + 1
    local end_idx = math.min(#food_list, self.page * ITEMS_PER_PAGE)
    local inv = (self.state and self.state.inventory) or {}

    local prepared = {}
    local max_inner_h = Screen:scaleBySize(58)
    for i = start_idx, end_idx do
        local fid = food_list[i]
        local food = Engine.FOODS[fid]
        if food then
            local qty = inv[fid] or 0
            local inner_col = self:buildCardContent(food, qty, max_inner_w)
            local h = inner_col:getSize().h
            if h > max_inner_h then
                max_inner_h = h
            end
            table.insert(prepared, { food = food, qty = qty, inner_col = inner_col })
        end
    end

    local nav_h = Screen:scaleBySize(32)
    local nav_gap = Size.padding.small
    local grid_h = body_h - inner_pad * 2 - hint_h - nav_h - nav_gap
    local min_card_h = max_inner_h + Size.padding.small * 2 + Size.border.button * 2
    local card_h = math.max(min_card_h, math.floor((grid_h - col_gap) / 2))

    local cards = {}
    for _, item in ipairs(prepared) do
        table.insert(cards, self:wrapFoodCard(item.food, item.qty, item.inner_col, card_w, card_h))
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

    local btn_w = Screen:scaleBySize(56)
    local btn_up = UIHelpers.buildNavButton("▲", self.page > 1, -1, btn_w, nav_h, self.nav_targets)
    local btn_down = UIHelpers.buildNavButton("▼", self.page < total_pages, 1, btn_w, nav_h, self.nav_targets)
    local page_tw = TextWidget:new{
        text = string.format("%d / %d", self.page, total_pages),
        face = Font:getFace("smallinfofont", 15),
        bold = true,
        fgcolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
    }
    local nav_row = HorizontalGroup:new{
        align = "center",
        btn_up,
        HorizontalSpan:new{ width = Size.padding.large },
        page_tw,
        HorizontalSpan:new{ width = Size.padding.large },
        btn_down,
    }

    local content_col = VerticalGroup:new{ align = "center" }
    if hint_tw then
        table.insert(content_col, hint_tw)
        table.insert(content_col, VerticalSpan:new{ width = Size.padding.small })
    end
    table.insert(content_col, grid_col)
    table.insert(content_col, VerticalSpan:new{ width = nav_gap })
    table.insert(content_col, nav_row)

    local final_body_h = math.max(body_h, content_col:getSize().h + inner_pad * 2)
    local dialog_h = title_h + final_body_h + Size.border.window * 2

    local body = CenterContainer:new{
        dimen = Geom:new{ w = frame_inner_w, h = final_body_h },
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

function FeedDialog:onTap(_, ges)
    if ges and ges.pos then
        if self.frame and self.frame.dimen and not UIHelpers.pointInDimen(self.frame.dimen, ges.pos) then
            self:closeDialog()
            return true
        end
        for _, target in ipairs(self.nav_targets) do
            if UIHelpers.pointInDimen(target.widget and target.widget.dimen, ges.pos) then
                self.page = self.page + target.delta
                self:buildLayout()
                UIManager:setDirty(self, "ui")
                return true
            end
        end
        for _, entry in ipairs(self.card_targets) do
            if UIHelpers.pointInDimen(entry.widget and entry.widget.dimen, ges.pos) then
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
    self.card_targets = {}
    self.nav_targets = {}
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
end

return FeedDialog
