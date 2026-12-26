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

local BestiaryDialog = InputContainer:extend{
    name = "kindlepet_bestiary_dialog",
    plugin_dir = "",
    sprite_dir = "",
    state = nil,
    lang = "es",
    target_dimen = nil,
    on_close = nil,
}

function BestiaryDialog:init()
    if not self.sprite_dir or self.sprite_dir == "" then
        self.sprite_dir = Engine.getSpriteDir(self.plugin_dir, self.state)
    end
    self.is_open = true
    self.page = 1
    self.selected_entry = nil
    self.card_targets = {}
    self.nav_targets = {}
    self.back_target = nil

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

function BestiaryDialog:getEntries()
    local entries = {}
    local now = os.time()
    local pet = self.state and self.state.pet
    if pet and pet.alive and pet.stage and pet.stage ~= "egg" then
        table.insert(entries, {
            name = pet.name or "Mochi",
            species = pet.species,
            stage = pet.stage,
            age_days = Engine.getPetAgeDays(pet, now),
            reading_minutes = pet.reading_minutes_with_pet or 0,
            death_reason = pet.alive and "alive" or "neglect",
            is_current = true,
            born_at = pet.hatched_at or pet.born_at or now,
            died_at = pet.died_at,
        })
    end
    for _, entry in ipairs((self.state and self.state.memorial) or {}) do
        table.insert(entries, entry)
    end
    return entries
end

function BestiaryDialog:getEntrySprite(entry)
    local species = entry and entry.species
    local stage = entry and entry.stage
    if species then
        local valid_stage = (stage == "baby" or stage == "young" or stage == "adult") and stage or "baby"
        return self.sprite_dir .. Engine.getSpriteName({
            alive = true,
            species = species,
            stage = valid_stage,
        }, "happy")
    end
    return self.sprite_dir .. "icon_pet_paw.png"
end

function BestiaryDialog:getDeathReasonLabel(entry, lang)
    local t = I18n.t
    local reason = entry and entry.death_reason
    if entry and entry.is_current and reason == "alive" then
        return t(lang, "death_reason_alive")
    elseif reason == "old_age" then
        if entry.perfect_care then
            return t(lang, "death_reason_old_age_perfect")
        end
        return t(lang, "death_reason_old_age")
    elseif reason == "neglect" then
        return t(lang, "death_reason_neglect")
    elseif reason == "reset" then
        return t(lang, "death_reason_reset")
    end
    return t(lang, "death_reason_unknown")
end

local REASON_STAMPS = {
    old_age = "stamp_crown.png",
    neglect = "stamp_skull.png",
    reset = "stamp_reset.png",
}

function BestiaryDialog:getStampSprite(entry)
    return entry and REASON_STAMPS[entry.death_reason] or nil
end

function BestiaryDialog:getStatusIcon(entry)
    if entry and entry.is_current and entry.death_reason == "alive" then
        return "badge_heart.png"
    end
    return self:getStampSprite(entry) or "icon_pet_paw.png"
end

function BestiaryDialog:buildDetailRow(icon_file, text_str, row_w, icon_size)
    local left_indent = Screen:scaleBySize(18)
    local gap = Size.padding.default
    local text_w = math.max(80, row_w - left_indent - icon_size - gap)
    local icon_img = ImageWidget:new{
        file = self.sprite_dir .. icon_file,
        width = icon_size,
        height = icon_size,
        alpha = true,
    }
    local icon_box = CenterContainer:new{
        dimen = Geom:new{ w = icon_size, h = icon_size },
        icon_img,
    }
    local label_tw = TextWidget:new{
        text = text_str,
        face = Font:getFace("smallinfofont", 14),
        fgcolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
        max_width = text_w,
    }
    local row_h = math.max(icon_size, label_tw:getSize().h)
    return LeftContainer:new{
        dimen = Geom:new{ w = row_w, h = row_h },
        HorizontalGroup:new{
            align = "center",
            HorizontalSpan:new{ width = left_indent },
            icon_box,
            HorizontalSpan:new{ width = gap },
            LeftContainer:new{
                dimen = Geom:new{ w = text_w, h = row_h },
                label_tw,
            },
        },
    }
end

function BestiaryDialog:buildDetailCard(entry, inner_w, body_h, lang)
    local t = I18n.t
    local pad = Size.padding.small
    local row_w = inner_w - pad * 4
    local sprite_size = math.min(Screen:scaleBySize(64), math.floor(body_h * 0.21))
    local icon_size = Screen:scaleBySize(20)

    local sp_label = entry.species and t(lang, Engine.getSpeciesLabelKey(entry.species)) or "?"
    local st_label = t(lang, Engine.getStageLabelKey({
        alive = true,
        stage = entry.stage or "baby",
    }))
    local pet_name = entry.name or "Mochi"
    if entry.is_current then
        pet_name = pet_name .. " • " .. t(lang, "pet_status_current")
    end

    local sprite_box = FrameContainer:new{
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        bordersize = UIHelpers.STYLE.card_border,
        radius = UIHelpers.STYLE.card_radius,
        padding = Size.padding.small,
        ImageWidget:new{
            file = self:getEntrySprite(entry),
            width = sprite_size,
            height = sprite_size,
            alpha = true,
        },
    }

    local name_tw = TextWidget:new{
        text = pet_name,
        face = Font:getFace("cfont", 17),
        bold = true,
        fgcolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
        max_width = row_w,
    }

    local stamp_file = self:getStampSprite(entry)
    local side_indent = Screen:scaleBySize(18)
    local stamp_gap = Screen:scaleBySize(14)
    local max_stamp_size = math.min(Screen:scaleBySize(108), math.floor(row_w * 0.26))
    local info_w = stamp_file and math.max(120, row_w - max_stamp_size - stamp_gap - side_indent) or row_w

    local info_col = VerticalGroup:new{
        align = "left",
        self:buildDetailRow("icon_pet_paw.png", t(lang, "pet_card_species_stage", sp_label, st_label), info_w, icon_size),
        VerticalSpan:new{ width = Screen:scaleBySize(8) },
        self:buildDetailRow("icon_history.png", t(lang, "pet_card_days", entry.age_days or 0), info_w, icon_size),
        VerticalSpan:new{ width = Screen:scaleBySize(8) },
        self:buildDetailRow("icon_instructions.png", t(lang, "pet_card_reading", entry.reading_minutes or 0), info_w, icon_size),
        VerticalSpan:new{ width = Screen:scaleBySize(8) },
        self:buildDetailRow(self:getStatusIcon(entry), self:getDeathReasonLabel(entry, lang), info_w, icon_size),
    }

    local back_icon_size = Screen:scaleBySize(16)
    local back_tw = TextWidget:new{
        text = t(lang, "btn_back"),
        face = Font:getFace("smallinfofont", 14),
        bold = true,
        fgcolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
    }
    local back_row = HorizontalGroup:new{
        align = "center",
        ImageWidget:new{
            file = self.sprite_dir .. "arrow_left.png",
            width = back_icon_size,
            height = back_icon_size,
            alpha = true,
        },
        HorizontalSpan:new{ width = Size.padding.small },
        back_tw,
    }
    local back_btn = FrameContainer:new{
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        bordersize = UIHelpers.STYLE.card_border,
        radius = UIHelpers.STYLE.card_radius,
        padding_top = Screen:scaleBySize(4),
        padding_bottom = Screen:scaleBySize(4),
        padding_left = Size.padding.large,
        padding_right = Size.padding.large,
        back_row,
    }
    self.back_target = back_btn

    local info_h = info_col:getSize().h
    local info_box
    if stamp_file then
        local stamp_size = math.min(info_h, max_stamp_size)
        local stamp_slot_w = row_w - info_w - stamp_gap - side_indent
        info_box = HorizontalGroup:new{
            align = "center",
            LeftContainer:new{
                dimen = Geom:new{ w = info_w, h = info_h },
                info_col,
            },
            HorizontalSpan:new{ width = stamp_gap },
            RightContainer:new{
                dimen = Geom:new{ w = stamp_slot_w, h = info_h },
                ImageWidget:new{
                    file = self.sprite_dir .. stamp_file,
                    width = stamp_size,
                    height = stamp_size,
                    alpha = true,
                },
            },
            HorizontalSpan:new{ width = side_indent },
        }
    else
        info_box = LeftContainer:new{
            dimen = Geom:new{ w = row_w, h = info_h },
            info_col,
        }
    end

    local card_col = VerticalGroup:new{
        align = "center",
        sprite_box,
        VerticalSpan:new{ width = Screen:scaleBySize(4) },
        name_tw,
        VerticalSpan:new{ width = Size.padding.small },
        info_box,
        VerticalSpan:new{ width = Size.padding.large },
        back_btn,
    }

    return CenterContainer:new{
        dimen = Geom:new{ w = inner_w, h = body_h },
        card_col,
    }
end

function BestiaryDialog:buildEntryCard(entry, card_w, card_h)
    local t = I18n.t
    local lang = self.lang or "es"
    local pad = Size.padding.small
    local border = UIHelpers.STYLE.card_border
    local gap = Size.padding.small
    local inner_w = math.max(80, card_w - pad * 2 - border * 2)
    local inner_h = math.max(Screen:scaleBySize(28), card_h - pad * 2 - border * 2)
    local sprite_size = math.min(Screen:scaleBySize(34), inner_h)
    local stamp_file = self:getStampSprite(entry)
    local stamp_size = math.min(Screen:scaleBySize(38), inner_h)
    local stamp_w = stamp_file and (stamp_size + gap) or 0
    local text_w = math.max(60, inner_w - sprite_size - gap - stamp_w)

    local sp_label = entry.species and t(lang, Engine.getSpeciesLabelKey(entry.species)) or "?"
    local st_label = t(lang, Engine.getStageLabelKey({
        alive = true,
        stage = entry.stage or "baby",
    }))
    local title_text = entry.name or "Mochi"
    if entry.is_current then
        title_text = title_text .. " • " .. t(lang, "pet_status_current")
    end
    local sub_text = string.format("%s (%s) • %d d • %d min", sp_label, st_label, entry.age_days or 0, entry.reading_minutes or 0)

    local img = ImageWidget:new{
        file = self:getEntrySprite(entry),
        width = sprite_size,
        height = sprite_size,
        alpha = true,
    }

    local top_tw = TextWidget:new{
        text = title_text,
        face = Font:getFace("smallinfofont", 14),
        bold = true,
        fgcolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
        max_width = text_w,
    }
    local sub_tw = TextWidget:new{
        text = sub_text,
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
    if stamp_file then
        table.insert(row, HorizontalSpan:new{ width = gap })
        table.insert(row, RightContainer:new{
            dimen = Geom:new{ w = stamp_size, h = inner_h },
            ImageWidget:new{
                file = self.sprite_dir .. stamp_file,
                width = stamp_size,
                height = stamp_size,
                alpha = true,
            },
        })
    end

    local card = FrameContainer:new{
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

    table.insert(self.card_targets, {
        widget = card,
        entry = entry,
    })

    return card
end

function BestiaryDialog:buildLayout()
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
    self.card_targets = {}
    self.nav_targets = {}
    self.back_target = nil

    local t = I18n.t
    local lang = self.lang or "es"
    local dialog_w, stage_box_h = UIHelpers.resolveStageBoxDimen(self.target_dimen)

    local entries = self:getEntries()
    local is_detail = (self.selected_entry ~= nil)

    local title_bar = TitleBar:new{
        width = dialog_w - Size.border.window * 2,
        title = is_detail and (self.selected_entry.name or "Mochi") or t(lang, "pets_album_title", #entries),
        with_bottom_line = true,
        show_parent = self,
        close_callback = function()
            if self.selected_entry then
                self:exitDetail()
            else
                self:closeDialog()
            end
        end,
    }

    local title_h = title_bar:getSize().h
    local inner_pad = Size.padding.small
    local inner_w = dialog_w - Size.border.window * 2
    local card_w = inner_w - inner_pad * 2
    local body_h = math.max(Screen:scaleBySize(220), stage_box_h - title_h - Size.border.window * 2)
    local dialog_h = title_h + body_h + Size.border.window * 2

    local body_widget

    if is_detail then
        body_widget = self:buildDetailCard(self.selected_entry, inner_w, body_h, lang)
    elseif #entries == 0 then
        body_widget = CenterContainer:new{
            dimen = Geom:new{ w = inner_w, h = body_h },
            TextBoxWidget:new{
                text = t(lang, "pets_album_empty"),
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

function BestiaryDialog:exitDetail()
    self.selected_entry = nil
    self:buildLayout()
    UIManager:setDirty(self, "ui")
end

function BestiaryDialog:onTap(_, ges)
    if ges and ges.pos then
        if self.frame and self.frame.dimen and not UIHelpers.pointInDimen(self.frame.dimen, ges.pos) then
            self:closeDialog()
            return true
        end
        if self.selected_entry then
            if self.back_target and UIHelpers.pointInDimen(self.back_target.dimen, ges.pos) then
                self:exitDetail()
            end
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
        for _, target in ipairs(self.card_targets) do
            if UIHelpers.pointInDimen(target.widget and target.widget.dimen, ges.pos) then
                self.selected_entry = target.entry
                self:buildLayout()
                UIManager:setDirty(self, "ui")
                return true
            end
        end
    end
    return true
end

function BestiaryDialog:closeDialog()
    if not self.is_open then
        return
    end
    self.is_open = false
    UIManager:close(self)
    if self.on_close then
        self.on_close()
    end
end

function BestiaryDialog:onClose()
    if self.selected_entry then
        self:exitDetail()
        return true
    end
    self:closeDialog()
    return true
end

function BestiaryDialog:onSuspend()
    if self.is_open then
        self.is_open = false
        UIManager:close(self)
    end
end
BestiaryDialog.onEnterStandby = BestiaryDialog.onSuspend

function BestiaryDialog:onCloseWidget()
    self.is_open = false
    self.card_targets = {}
    self.nav_targets = {}
    self.back_target = nil
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
end

return BestiaryDialog
