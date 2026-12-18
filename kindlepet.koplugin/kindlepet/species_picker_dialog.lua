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

local SpeciesPickerDialog = InputContainer:extend{
    name = "kindlepet_species_picker",
    plugin_dir = "",
    sprite_dir = "",
    state = nil,
    lang = "es",
    target_dimen = nil,
    on_select = nil,
    on_cancel = nil,
}

function SpeciesPickerDialog:init()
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

function SpeciesPickerDialog:buildCardContent(species, card_inner_w, sprite_size)
    local lang = self.lang or "es"
    local label = I18n.t(lang, Engine.getSpeciesLabelKey(species))

    local img = ImageWidget:new{
        file = string.format("%s%s_baby_happy.png", self.sprite_dir, species),
        width = sprite_size,
        height = sprite_size,
        alpha = true,
    }
    local name_tw = TextWidget:new{
        text = label,
        face = Font:getFace("smallinfofont", 14),
        bold = true,
        fgcolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
        max_width = card_inner_w,
    }

    return VerticalGroup:new{
        align = "center",
        img,
        VerticalSpan:new{ width = Screen:scaleBySize(3) },
        name_tw,
    }
end

function SpeciesPickerDialog:wrapSpeciesCard(species, inner_col, card_w, max_inner_h)
    local pad = Size.padding.small
    local border = UIHelpers.STYLE.card_border
    local card_inner_w = math.max(50, card_w - pad * 2 - border * 2)
    local card_inner_h = math.max(inner_col:getSize().h, max_inner_h)

    local card = FrameContainer:new{
        width = card_w,
        height = card_inner_h + pad * 2 + border * 2,
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        bordersize = border,
        radius = UIHelpers.STYLE.card_radius,
        padding = pad,
        CenterContainer:new{
            dimen = Geom:new{ w = card_inner_w, h = card_inner_h },
            inner_col,
        },
    }

    table.insert(self.card_targets, {
        widget = card,
        species = species,
    })

    return card
end

function SpeciesPickerDialog:buildLayout()
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
    self.card_targets = {}

    local t = I18n.t
    local lang = self.lang or "es"
    local dialog_w, stage_box_h = UIHelpers.resolveStageBoxDimen(self.target_dimen)

    local inner_pad = Size.padding.small
    local inner_w = dialog_w - inner_pad * 2 - Size.border.window * 2
    local col_gap = Size.padding.small
    local cols = 4
    local card_w = math.floor((inner_w - col_gap * (cols - 1)) / cols)
    local max_inner_w = math.max(44, card_w - Size.padding.small * 2 - Size.border.button * 2)
    local sprite_size = math.min(Screen:scaleBySize(40), math.floor(stage_box_h * 0.13))

    local title_bar = TitleBar:new{
        width = dialog_w - Size.border.window * 2,
        title = t(lang, "species_picker_title"),
        with_bottom_line = true,
        show_parent = self,
        close_callback = function()
            self:cancelDialog()
        end,
    }

    local prepared = {}
    local max_inner_h = sprite_size + Screen:scaleBySize(18)
    for _, sp in ipairs(Engine.SPECIES_ORDER) do
        local inner_col = self:buildCardContent(sp, max_inner_w, sprite_size)
        local h = inner_col:getSize().h
        if h > max_inner_h then
            max_inner_h = h
        end
        table.insert(prepared, { species = sp, inner_col = inner_col })
    end

    local grid = VerticalGroup:new{ align = "center" }
    local row = nil
    for idx, item in ipairs(prepared) do
        local col_idx = ((idx - 1) % cols) + 1
        if col_idx == 1 then
            if idx > 1 then
                table.insert(grid, VerticalSpan:new{ width = col_gap })
            end
            row = HorizontalGroup:new{ align = "center" }
            table.insert(grid, row)
        else
            table.insert(row, HorizontalSpan:new{ width = col_gap })
        end
        table.insert(row, self:wrapSpeciesCard(item.species, item.inner_col, card_w, max_inner_h))
    end

    local title_h = title_bar:getSize().h
    local body_h = math.max(grid:getSize().h + inner_pad * 2, stage_box_h - title_h - Size.border.window * 2)
    local dialog_h = title_h + body_h + Size.border.window * 2

    local body = CenterContainer:new{
        dimen = Geom:new{ w = dialog_w - Size.border.window * 2, h = body_h },
        grid,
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

function SpeciesPickerDialog:onTap(_, ges)
    if ges and ges.pos then
        if self.frame and self.frame.dimen and not UIHelpers.pointInDimen(self.frame.dimen, ges.pos) then
            self:cancelDialog()
            return true
        end
        for _, target in ipairs(self.card_targets) do
            if UIHelpers.pointInDimen(target.widget and target.widget.dimen, ges.pos) then
                local sp = target.species
                self:closeOnly()
                if self.on_select then
                    self.on_select(sp)
                end
                return true
            end
        end
    end
    return true
end

function SpeciesPickerDialog:closeOnly()
    if not self.is_open then
        return
    end
    self.is_open = false
    UIManager:close(self)
end

function SpeciesPickerDialog:cancelDialog()
    if not self.is_open then
        return
    end
    self:closeOnly()
    if self.on_cancel then
        self.on_cancel()
    end
end

function SpeciesPickerDialog:onClose()
    self:cancelDialog()
    return true
end

function SpeciesPickerDialog:onSuspend()
    if self.is_open then
        self.is_open = false
        UIManager:close(self)
    end
end
SpeciesPickerDialog.onEnterStandby = SpeciesPickerDialog.onSuspend

function SpeciesPickerDialog:onCloseWidget()
    self.is_open = false
    self.card_targets = {}
    if self[1] then
        self[1]:free()
        self[1] = nil
    end
end

return SpeciesPickerDialog
