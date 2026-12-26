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

local ITEMS_PER_PAGE = 4

local MemorialDialog = InputContainer:extend{
    name = "kindlepet_memorial_dialog",
    plugin_dir = "",
    sprite_dir = "",
    state = nil,
    lang = "es",
    target_dimen = nil,
    on_close = nil,
}

function MemorialDialog:init()
    if not self.sprite_dir or self.sprite_dir == "" then
        self.sprite_dir = Engine.getSpriteDir(self.plugin_dir, self.state)
    end
    self.is_open = true
    self.page = 1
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

function MemorialDialog:getEntrySprite(entry)
    local kind = entry and entry.kind
    if kind == "feed" then
        local food = entry.food_id and Engine.FOODS[entry.food_id]
        return self.sprite_dir .. (food and food.sprite or "stat_hunger_10.png")
    elseif kind == "streak_restore" then
        return self.sprite_dir .. "food_golden_candy.png"
    elseif kind == "clean" then
        return self.sprite_dir .. "stat_hygiene_10.png"
    elseif kind == "pet" then
        return self.sprite_dir .. "menu_pet.png"
    elseif kind == "game" then
        return self.sprite_dir .. ((entry.game_id == "rps") and "menu_rps.png" or "menu_cups.png")
    elseif kind == "hatch" then
        if entry.species then
            return self.sprite_dir .. Engine.getSpriteName({
                alive = true,
                species = entry.species,
                stage = "baby",
            }, "happy")
        end
        return self.sprite_dir .. "egg.png"
    elseif kind == "evolve" then
        return self.sprite_dir .. "icon_evolution.png"
    elseif kind == "goal" or kind == "extra_goal" then
        return self.sprite_dir .. "icon_goal.png"
    elseif kind == "ticket" then
        return self.sprite_dir .. "icon_ticket.png"
    elseif kind == "vacation_start" or kind == "vacation_end" then
        return self.sprite_dir .. "icon_vacation.png"
    elseif kind == "old_age" then
        return self.sprite_dir .. "icon_crown.png"
    end
    return self.sprite_dir .. "icon_pet_paw.png"
end

function MemorialDialog:formatEntryText(entry, lang)
    local t = I18n.t
    local kind = entry and entry.kind
    local pet_name = (entry and entry.pet_name and entry.pet_name ~= "") and entry.pet_name or "Mochi"
    if kind == "feed" then
        local food = entry.food_id and Engine.FOODS[entry.food_id]
        local food_name = food and t(lang, food.name_key) or (entry.food_id or "Food")
        return t(lang, "act_feed", food_name, entry.hunger or 0, entry.happiness or 0)
    elseif kind == "clean" then
        return t(lang, "act_clean", entry.hygiene or 0)
    elseif kind == "pet" then
        return t(lang, "act_pet", entry.happiness or 0)
    elseif kind == "game" then
        local game_key = (entry.game_id == "rps") and "mood_menu_rps" or "mood_menu_cups"
        return t(lang, "act_game", t(lang, game_key), entry.happiness or 0)
    elseif kind == "hatch" then
        local sp_name = t(lang, Engine.getSpeciesLabelKey(entry.species))
        return t(lang, "act_hatch", pet_name, sp_name)
    elseif kind == "evolve" then
        local st_name = t(lang, Engine.getStageLabelKey({ alive = true, stage = entry.stage or "young" }))
        return t(lang, "act_evolve", pet_name, st_name)
    elseif kind == "goal" then
        return t(lang, "act_goal", entry.foods_count or 1)
    elseif kind == "extra_goal" then
        return t(lang, "act_extra_goal", entry.foods_count or 1)
    elseif kind == "ticket" then
        return t(lang, "act_ticket")
    elseif kind == "streak_restore" then
        return t(lang, "act_streak_restore", entry.streak or 1)
    elseif kind == "vacation_start" then
        return t(lang, "act_vacation_start")
    elseif kind == "vacation_end" then
        return t(lang, "act_vacation_end")
    elseif kind == "old_age" then
        return t(lang, "act_old_age", pet_name, entry.age_days or 21)
    end
    return pet_name
end

function MemorialDialog:buildEntryCard(entry, card_w, card_h)
    local lang = self.lang or "es"
    local pad = Size.padding.small
    local border = UIHelpers.STYLE.card_border
    local gap = Size.padding.small
    local inner_w = math.max(80, card_w - pad * 2 - border * 2)
    local inner_h = math.max(Screen:scaleBySize(28), card_h - pad * 2 - border * 2)
    local sprite_size = math.min(Screen:scaleBySize(34), inner_h)
    local text_w = math.max(60, inner_w - sprite_size - gap)

    local img = ImageWidget:new{
        file = self:getEntrySprite(entry),
        width = sprite_size,
        height = sprite_size,
        alpha = true,
    }

    local date_str = os.date("%d/%m %H:%M", entry.ts or os.time())
    local sub_str = date_str
    if entry.pet_name and entry.pet_name ~= "" then
        sub_str = entry.pet_name .. " • " .. date_str
    end

    local top_tw = TextWidget:new{
        text = self:formatEntryText(entry, lang),
        face = Font:getFace("smallinfofont", 14),
        bold = true,
        fgcolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
        max_width = text_w,
    }
    local sub_tw = TextWidget:new{
        text = sub_str,
        face = Font:getFace("x_smallinfofont", 12),
        fgcolor = Blitbuffer.COLOR_GRAY_3,
        bgcolor = Blitbuffer.COLOR_WHITE,
        max_width = text_w,
    }

    local text_col = VerticalGroup:new{
        align = "left",
        top_tw,
        VerticalSpan:new{ width = Screen:scaleBySize(2) },
        sub_tw,
    }

    local row = HorizontalGroup:new{
        align = "center",
        img,
        HorizontalSpan:new{ width = gap },
        LeftContainer:new{
            dimen = Geom:new{ w = text_w, h = inner_h },
            text_col,
        },
    }

    return FrameContainer:new{
        width = card_w,
        height = card_h,
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        bordersize = border,
        radius = UIHelpers.STYLE.card_radius,
        padding = pad,
        LeftContainer:new{
            dimen = Geom:new{ w = inner_w, h = inner_h },
            row,
        },
    }
end

function MemorialDialog:buildLayout()
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
    self.nav_targets = {}

    local t = I18n.t
    local lang = self.lang or "es"
    local dialog_w, stage_box_h = UIHelpers.resolveStageBoxDimen(self.target_dimen)

    local title_bar = TitleBar:new{
        width = dialog_w - Size.border.window * 2,
        title = t(lang, "activity_title"),
        with_bottom_line = true,
        show_parent = self,
        close_callback = function()
            self:closeDialog()
        end,
    }

    local title_h = title_bar:getSize().h
    local inner_pad = Size.padding.small
    local inner_w = dialog_w - Size.border.window * 2
    local card_w = inner_w - inner_pad * 2
    local body_h = math.max(Screen:scaleBySize(220), stage_box_h - title_h - Size.border.window * 2)
    local dialog_h = title_h + body_h + Size.border.window * 2

    local entries = (self.state and self.state.activity_log) or {}
    local body_widget

    if #entries == 0 then
        body_widget = CenterContainer:new{
            dimen = Geom:new{ w = inner_w, h = body_h },
            TextBoxWidget:new{
                text = t(lang, "activity_empty"),
                face = Font:getFace("cfont", 17),
                width = card_w,
                alignment = "center",
            },
        }
    else
        local total_pages = math.max(1, math.ceil(#entries / ITEMS_PER_PAGE))
        if self.page < 1 then
            self.page = 1
        elseif self.page > total_pages then
            self.page = total_pages
        end

        local nav_h = Screen:scaleBySize(34)
        local row_gap = Screen:scaleBySize(4)
        local nav_gap = Size.padding.small
        local list_h = math.max(
            Screen:scaleBySize(160),
            body_h - inner_pad * 2 - nav_h - nav_gap
        )
        local card_h = math.max(
            Screen:scaleBySize(42),
            math.floor((list_h - row_gap * (ITEMS_PER_PAGE - 1)) / ITEMS_PER_PAGE)
        )

        local start_idx = (self.page - 1) * ITEMS_PER_PAGE + 1
        local end_idx = math.min(#entries, self.page * ITEMS_PER_PAGE)
        local cards_col = VerticalGroup:new{ align = "center" }
        for i = start_idx, end_idx do
            if i > start_idx then
                table.insert(cards_col, VerticalSpan:new{ width = row_gap })
            end
            table.insert(cards_col, self:buildEntryCard(entries[i], card_w, card_h))
        end

        local list_box = FrameContainer:new{
            width = card_w,
            height = list_h,
            bordersize = 0,
            margin = 0,
            padding = 0,
            cards_col,
        }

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

        body_widget = CenterContainer:new{
            dimen = Geom:new{ w = inner_w, h = body_h },
            VerticalGroup:new{
                align = "center",
                list_box,
                VerticalSpan:new{ width = nav_gap },
                nav_row,
            },
        }
    end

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
            body_widget,
        },
    }

    self[1] = UIHelpers.positionInStageBox(self.frame, self.target_dimen, dialog_w, dialog_h)
    self.dimen = self[1].dimen
end

function MemorialDialog:onTap(_, ges)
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
    end
    return true
end

function MemorialDialog:closeDialog()
    if not self.is_open then
        return
    end
    self.is_open = false
    UIManager:close(self)
    if self.on_close then
        self.on_close()
    end
end

function MemorialDialog:onClose()
    self:closeDialog()
    return true
end

function MemorialDialog:onSuspend()
    if self.is_open then
        self.is_open = false
        UIManager:close(self)
    end
end
MemorialDialog.onEnterStandby = MemorialDialog.onSuspend

function MemorialDialog:onCloseWidget()
    self.is_open = false
    self.nav_targets = {}
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
end

return MemorialDialog
