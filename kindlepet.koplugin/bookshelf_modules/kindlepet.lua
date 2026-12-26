local MODULE_DIR = ...
if type(MODULE_DIR) ~= "string" or MODULE_DIR == "" then
    local src = debug.getinfo(1, "S").source or ""
    MODULE_DIR = src:match("^@(.+)/[^/]+$") or "."
end

local PLUGIN_DIR = MODULE_DIR:gsub("/bookshelf_modules/?$", "") .. "/"

local Blitbuffer = require("ffi/blitbuffer")
local BottomContainer = require("ui/widget/container/bottomcontainer")
local ButtonDialog = require("ui/widget/buttondialog")
local CenterContainer = require("ui/widget/container/centercontainer")
local Event = require("ui/event")
local Font = require("ui/font")
local FrameContainer = require("ui/widget/container/framecontainer")
local Geom = require("ui/geometry")
local ImageWidget = require("ui/widget/imagewidget")
local OverlapGroup = require("ui/widget/overlapgroup")
local Size = require("ui/size")
local TextWidget = require("ui/widget/textwidget")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Widget = require("ui/widget/widget")

local ok_kit, Kit = pcall(require, "lib/bookshelf_module_kit")
if not ok_kit or type(Kit) ~= "table" then
    Kit = nil
end

local function loadLocal(mod_name, rel_path)
    if package.loaded[mod_name] then
        return package.loaded[mod_name]
    end
    local ok, mod = pcall(require, mod_name)
    if ok and mod then
        return mod
    end
    mod = dofile(PLUGIN_DIR .. rel_path)
    package.loaded[mod_name] = mod
    return mod
end

-- Load engine before storage because storage requires("kindlepet/engine")
local Engine = loadLocal("kindlepet/engine", "kindlepet/engine.lua")
local I18n = loadLocal("kindlepet/i18n", "kindlepet/i18n.lua")
local Storage = loadLocal("kindlepet/storage", "kindlepet/storage.lua")

local last_rendered_sig = nil

local function readSnapshot(now)
    now = now or os.time()
    local state = Storage.load(now)
    Engine.tick(state, now)
    local pet = state.pet
    local lang = I18n.resolveLanguage(state.settings and state.settings.language)
    local display_name = (pet.stage == "egg") and I18n.t(lang, "stage_egg") or (pet.name or "KindlePet")
    local sprite_name = Engine.getSpriteName(pet)
    local badge_file = Engine.getStatusBadge(pet)
    local indicator_file = badge_file
    if not indicator_file and pet.alive and pet.stage ~= "egg" and (pet.poops or 0) > 0 then
        indicator_file = "poop.png"
    end
    local sig = table.concat({
        tostring(sprite_name),
        tostring(display_name),
        tostring(indicator_file or ""),
        tostring(lang),
        tostring(Engine.isColorMode(state)),
    }, "|")
    return state, pet, lang, display_name, sprite_name, indicator_file, sig
end

local function getLivePlugin()
    if Kit and Kit.plugin then
        local ok, plugin = pcall(Kit.plugin, MODULE_DIR)
        if ok and plugin then
            return plugin
        end
    end
    return nil
end

local function openKindlePet()
    local plugin = getLivePlugin()
    if plugin and plugin.onOpenKindlePet then
        plugin:onOpenKindlePet()
        return
    end
    UIManager:broadcastEvent(Event:new("OpenKindlePet"))
end

local SHELL_GRID_W = 32
local SHELL_GRID_H = 36

-- 32x36 classic Tamagotchi handheld shell (exact mirror of tools/generate_sprites.py).
-- Painted directly via Blitbuffer rectangles so exterior " " stays transparent without
-- relying on RGBA alpha-blitting (which can drop the shell on Kobo Clara Colour / 24-32bpp).
local TAMAGOTCHI_SHELL_GRID = {
    "             ######             ",
    "            ##....##            ",
    "            #..##..#            ",
    "            ##....##            ",
    "          ############          ",
    "        ###..........###        ",
    "      ##................##      ",
    "     #....................#     ",
    "    #.####################.#    ",
    "   #..#..................#..#   ",
    "   #..#..................#..#   ",
    "  #...#..................#...#  ",
    "  #...#..................#...#  ",
    "  #...#..................#...#  ",
    " #....#..................#....# ",
    " #....#..................#....# ",
    " #....#..................#....# ",
    " #....#..................#....# ",
    " #....#..................#...g# ",
    " #....#..................#...g# ",
    " #....#..................#...g# ",
    " #....#..................#...g# ",
    " #....#..................#...g# ",
    " #g...#..................#...g# ",
    "  #g..#..................#..g#  ",
    "  #g..#..................#..g#  ",
    "  #gg.#..................#.gg#  ",
    "   #g.####################.g#   ",
    "   #gg....................gg#   ",
    "    #g...###........###...g#    ",
    "     #g..###..####..###..g#     ",
    "     #gg......####......gg#     ",
    "      #ggg............ggg#      ",
    "       ##gggggggggggggg##       ",
    "         ##gggggggggg##         ",
    "           ##########           ",
}

local function classifyShellCell(ch, row, col)
    if ch == "#" then
        return "outline"
    elseif ch == "g" then
        return "shade"
    elseif ch == "." then
        local in_lcd = (col >= 7 and col <= 24 and row >= 9 and row <= 26)
        return in_lcd and "lcd" or "body"
    end
    return nil
end

local function compileShellRuns(grid)
    local runs = {}
    for row_idx, line in ipairs(grid) do
        local row = row_idx - 1
        local col = 0
        local len = #line
        while col < len do
            local kind = classifyShellCell(line:sub(col + 1, col + 1), row, col)
            if kind then
                local start_col = col
                col = col + 1
                while col < len and classifyShellCell(line:sub(col + 1, col + 1), row, col) == kind do
                    col = col + 1
                end
                table.insert(runs, {
                    row = row,
                    col = start_col,
                    len = col - start_col,
                    kind = kind,
                })
            else
                col = col + 1
            end
        end
    end
    return runs
end

local SHELL_RUNS = compileShellRuns(TAMAGOTCHI_SHELL_GRID)

local SHELL_PALETTE_COLOR = {
    outline = Blitbuffer.ColorRGB32(22, 28, 34, 255),
    shade = Blitbuffer.ColorRGB32(86, 166, 164, 255),
    body = Blitbuffer.ColorRGB32(136, 208, 206, 255),
    lcd = Blitbuffer.ColorRGB32(255, 255, 255, 255),
}

local SHELL_PALETTE_BW = {
    outline = Blitbuffer.COLOR_BLACK,
    shade = Blitbuffer.COLOR_GRAY_B,
    body = Blitbuffer.COLOR_WHITE,
    lcd = Blitbuffer.COLOR_WHITE,
}

local TamagotchiWidget = Widget:extend{
    width = 32,
    height = 36,
    is_color = false,
    pet_img = nil,
    pet_ox = 0,
    pet_oy = 0,
    ind_img = nil,
    ind_ox = 0,
    ind_oy = 0,
}

function TamagotchiWidget:getSize()
    return Geom:new{ w = self.width, h = self.height }
end

function TamagotchiWidget:paintTo(bb, x, y)
    local w = self.width
    local h = self.height
    self.dimen = Geom:new{ x = x, y = y, w = w, h = h }

    local use_rgb = self.is_color and type(bb.paintRectRGB32) == "function"
    local palette = use_rgb and SHELL_PALETTE_COLOR or SHELL_PALETTE_BW
    local paint_fn = use_rgb and bb.paintRectRGB32 or bb.paintRect

    for i = 1, #SHELL_RUNS do
        local run = SHELL_RUNS[i]
        local rx = x + math.floor(run.col * w / SHELL_GRID_W + 0.5)
        local rx2 = x + math.floor((run.col + run.len) * w / SHELL_GRID_W + 0.5)
        local ry = y + math.floor(run.row * h / SHELL_GRID_H + 0.5)
        local ry2 = y + math.floor((run.row + 1) * h / SHELL_GRID_H + 0.5)
        if rx2 > rx and ry2 > ry then
            paint_fn(bb, rx, ry, rx2 - rx, ry2 - ry, palette[run.kind])
        end
    end

    if self.pet_img then
        self.pet_img:paintTo(bb, x + self.pet_ox, y + self.pet_oy)
    end
    if self.ind_img then
        self.ind_img:paintTo(bb, x + self.ind_ox, y + self.ind_oy)
    end
end

function TamagotchiWidget:onCloseWidget()
    if self.pet_img and self.pet_img.free then
        self.pet_img:free()
    end
    self.pet_img = nil
    if self.ind_img and self.ind_img.free then
        self.ind_img:free()
    end
    self.ind_img = nil
end

local function buildTamagotchiWidget(sprite_dir, is_color, avail_w, icon_max_h, sprite_name, indicator_file)
    local scale_unit = math.min(avail_w / SHELL_GRID_W, icon_max_h / SHELL_GRID_H)
    local shell_w = math.max(SHELL_GRID_W, math.floor(SHELL_GRID_W * scale_unit))
    local shell_h = math.max(SHELL_GRID_H, math.floor(SHELL_GRID_H * scale_unit))

    local lcd_x = math.floor(shell_w * 7 / SHELL_GRID_W + 0.5)
    local lcd_y = math.floor(shell_h * 9 / SHELL_GRID_H + 0.5)
    local lcd_r = math.floor(shell_w * 25 / SHELL_GRID_W + 0.5)
    local lcd_b = math.floor(shell_h * 27 / SHELL_GRID_H + 0.5)
    local lcd_w = math.max(12, lcd_r - lcd_x)
    local lcd_h = math.max(12, lcd_b - lcd_y)
    local pet_pad = math.max(2, math.floor(math.min(lcd_w, lcd_h) * 0.08))
    local pet_size = math.max(14, math.min(lcd_w, lcd_h) - 2 * pet_pad)
    local pet_ox = lcd_x + math.floor((lcd_w - pet_size) / 2)
    local is_centered_sprite = (sprite_name == "egg.png" or sprite_name == "egg_wiggle.png" or sprite_name == "dead.png")
    local y_nudge = is_centered_sprite and 0 or math.floor(pet_size * 0.08)
    local pet_oy = math.min(lcd_b - pet_size - 1, lcd_y + math.floor((lcd_h - pet_size) / 2) + y_nudge)

    local pet_img = ImageWidget:new{
        file = sprite_dir .. sprite_name,
        width = pet_size,
        height = pet_size,
    }

    local ind_img, ind_ox, ind_oy = nil, 0, 0
    if indicator_file and pet_size >= 24 then
        local ind_size = math.max(10, math.floor(math.min(lcd_w, lcd_h) * 0.28))
        local ind_margin = math.max(1, math.floor(lcd_w * 0.04))
        ind_ox = lcd_r - ind_size - ind_margin
        ind_oy = lcd_y + ind_margin
        ind_img = ImageWidget:new{
            file = sprite_dir .. indicator_file,
            width = ind_size,
            height = ind_size,
        }
    end

    return TamagotchiWidget:new{
        width = shell_w,
        height = shell_h,
        is_color = is_color == true,
        pet_img = pet_img,
        pet_ox = pet_ox,
        pet_oy = pet_oy,
        ind_img = ind_img,
        ind_ox = ind_ox,
        ind_oy = ind_oy,
    }
end

local function buildPetOnlyWidget(sprite_dir, avail_w, icon_max_h, sprite_name, indicator_file)
    local box_size = math.max(32, math.min(avail_w, icon_max_h))
    local border_w = (Size and Size.border and Size.border.thin) or 1
    local inner_pad = math.max(3, math.floor(box_size * 0.08))
    local inner_size = math.max(16, box_size - 2 * inner_pad - 2 * border_w)

    local pet_img = ImageWidget:new{
        file = sprite_dir .. sprite_name,
        width = inner_size,
        height = inner_size,
    }

    local inner
    if indicator_file and inner_size >= 28 then
        local ind_size = math.max(10, math.floor(inner_size * 0.28))
        inner = OverlapGroup:new{
            allow_mirroring = false,
            dimen = Geom:new{ w = inner_size, h = inner_size },
            pet_img,
            ImageWidget:new{
                file = sprite_dir .. indicator_file,
                width = ind_size,
                height = ind_size,
                overlap_offset = { inner_size - ind_size, 0 },
            },
        }
    else
        inner = pet_img
    end

    return FrameContainer:new{
        width = box_size,
        height = box_size,
        bordersize = border_w,
        color = Blitbuffer.COLOR_BLACK,
        background = Blitbuffer.COLOR_WHITE,
        radius = math.max(4, math.floor(box_size * 0.1)),
        padding = inner_pad,
        CenterContainer:new{
            dimen = Geom:new{ w = inner_size, h = inner_size },
            inner,
        },
    }
end

local default_lang = I18n.resolveLanguage("auto")

local function showSettings(ctx)
    if not (ctx and ctx.config) then
        return
    end
    local _, _, lang = readSnapshot(os.time())
    local t = I18n.t
    local style = ctx.config:get("style", "tamagotchi")
    local show_name = ctx.config:get("show_name", false) == true

    local style_label = (style == "pet")
        and t(lang, "bookshelf_style_pet")
        or t(lang, "bookshelf_style_tamagotchi")
    local name_label = show_name and t(lang, "val_on") or t(lang, "val_off")

    local dlg
    dlg = ButtonDialog:new{
        title = t(lang, "bookshelf_title"),
        title_align = "center",
        buttons = {
            {{
                text = t(lang, "bookshelf_style_label", style_label),
                callback = function()
                    UIManager:close(dlg)
                    local next_style = (style == "tamagotchi") and "pet" or "tamagotchi"
                    ctx.config:set("style", next_style)
                    showSettings(ctx)
                end,
            }},
            {{
                text = t(lang, "bookshelf_show_name", name_label),
                callback = function()
                    UIManager:close(dlg)
                    ctx.config:set("show_name", not show_name)
                    showSettings(ctx)
                end,
            }},
            {{
                text = t(lang, "bookshelf_open_now"),
                callback = function()
                    UIManager:close(dlg)
                    openKindlePet()
                end,
            }},
            {{
                text = t(lang, "btn_close"),
                callback = function()
                    UIManager:close(dlg)
                end,
            }},
        },
    }
    UIManager:show(dlg)
end

return {
    key = "kindlepet_pet",
    title = I18n.t(default_lang, "bookshelf_title"),
    summary = I18n.t(default_lang, "bookshelf_summary"),
    pack = "KindlePet",
    aspect = "square",
    bare = true,
    self_sized = true,
    start_w = 1,
    start_h = 1,
    min_w = 1,
    min_h = 1,
    tap_feedback = true,

    cache_key = function(entry)
        local _, _, _, _, _, _, sig = readSnapshot(os.time())
        local style = (entry and entry.style) or "tamagotchi"
        local show_name = (entry and entry.show_name == true) or false
        return sig .. "|" .. tostring(style) .. "|" .. tostring(show_name)
    end,

    render = function(ctx)
        if ctx and type(ctx.refresh) == "function" then
            local plugin = getLivePlugin()
            if plugin and plugin.registerBookshelfRefresh then
                plugin:registerBookshelfRefresh(ctx.refresh)
            end
        end

        local state, _, _, display_name, sprite_name, indicator_file, sig = readSnapshot(os.time())
        last_rendered_sig = sig
        local sprite_dir = Engine.getSpriteDir(PLUGIN_DIR, state)

        local style = (ctx and ctx.config and ctx.config:get("style", "tamagotchi")) or "tamagotchi"
        local show_name = (ctx and ctx.config and ctx.config:get("show_name", false) == true) or false

        local mw = math.max(48, math.floor((ctx and ctx.width) or 120))
        local mh
        if ctx and ctx.height and ctx.height > 0 then
            mh = math.floor(ctx.height)
        else
            local cap = (ctx and ctx.max_height and ctx.max_height > 0) and math.floor(ctx.max_height) or 140
            mh = math.min(mw, cap, 140)
        end

        local pad = (ctx and ctx.preview) and math.floor(math.min(mw, mh) * 0.08) or 0
        local avail_w = math.max(36, mw - 2 * pad)
        local avail_h = math.max(36, mh - 2 * pad)

        local label_widget = nil
        local icon_max_h = avail_h
        local gap = 0
        if show_name and avail_h >= 78 then
            local fg = (Kit and Kit.COLOR_PRIMARY) or Blitbuffer.COLOR_BLACK
            local pt = avail_h >= 120 and 12 or 10
            label_widget = TextWidget:new{
                text = display_name,
                face = Font:getFace("smallinfofont", pt),
                bold = true,
                fgcolor = fg,
                max_width = avail_w,
            }
            local label_h = label_widget:getSize().h
            gap = math.max(2, math.floor(avail_h * 0.03))
            icon_max_h = math.max(32, avail_h - label_h - gap)
        end

        local icon_widget
        if style == "pet" then
            icon_widget = buildPetOnlyWidget(sprite_dir, avail_w, icon_max_h, sprite_name, indicator_file)
        else
            icon_widget = buildTamagotchiWidget(sprite_dir, Engine.isColorMode(state), avail_w, icon_max_h, sprite_name, indicator_file)
        end

        local content
        if label_widget then
            content = VerticalGroup:new{
                align = "center",
                icon_widget,
                VerticalSpan:new{ width = gap },
                label_widget,
            }
        else
            content = icon_widget
        end

        if ctx and ctx.surface == "shelf" and ctx.shelf_view == "spines" then
            return BottomContainer:new{
                dimen = Geom:new{ w = mw, h = mh },
                content,
            }
        end
        return CenterContainer:new{
            dimen = Geom:new{ w = mw, h = mh },
            content,
        }
    end,

    on_tap = function()
        openKindlePet()
    end,

    on_minute = function(ctx)
        local _, _, _, _, _, _, sig = readSnapshot(os.time())
        if sig ~= last_rendered_sig then
            last_rendered_sig = sig
            if ctx and type(ctx.refresh) == "function" then
                ctx.refresh()
            end
        end
    end,

    show_settings = showSettings,
}
