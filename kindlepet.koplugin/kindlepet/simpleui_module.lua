local SCRIPT_DIR = (debug.getinfo(1, "S").source:match("^@(.*/)") or "")
local PLUGIN_DIR = SCRIPT_DIR:gsub("/kindlepet/?$", "") .. "/"

local Blitbuffer = require("ffi/blitbuffer")
local CenterContainer = require("ui/widget/container/centercontainer")
local Device = require("device")
local Event = require("ui/event")
local Font = require("ui/font")
local FrameContainer = require("ui/widget/container/framecontainer")
local Geom = require("ui/geometry")
local GestureRange = require("ui/gesturerange")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local ImageWidget = require("ui/widget/imagewidget")
local InputContainer = require("ui/widget/container/inputcontainer")
local Size = require("ui/size")
local TextWidget = require("ui/widget/textwidget")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Screen = Device.screen

local function loadLocal(mod_name, rel_path)
    if package.loaded[mod_name] then
        return package.loaded[mod_name]
    end
    local ok, mod = pcall(require, mod_name)
    if ok and mod then
        return mod
    end
    mod = assert(dofile(PLUGIN_DIR .. rel_path))
    package.loaded[mod_name] = mod
    return mod
end

local Engine = loadLocal("kindlepet/engine", "kindlepet/engine.lua")
local I18n = loadLocal("kindlepet/i18n", "kindlepet/i18n.lua")
local Storage = loadLocal("kindlepet/storage", "kindlepet/storage.lua")

local M = {}

M.id = "kindlepet"
M.name = "KindlePet"
M.label = nil
M.category = "extras"
M.enabled_key = "kindlepet_on"
M.default_on = true
M.owns_chrome = true
M.fills_row_height = true

local function applyOneThirdWidth(pfx, only_if_unset)
    pfx = pfx or "simpleui_hs_"
    pcall(function()
        local Config = require("infra/sui_config")
        if not Config then
            return
        end
        if only_if_unset then
            local SUISettings = require("infra/sui_store")
            if SUISettings and SUISettings:get(pfx .. "bento_width_" .. M.id) ~= nil then
                return
            end
        end
        if type(Config.isBentoClassic) == "function" and Config.isBentoClassic(pfx) then
            if type(Config.setBentoPct) == "function" then
                Config.setBentoPct(35, M.id, pfx)
            end
        elseif type(Config.setBentoSpan) == "function" then
            Config.setBentoSpan(2, M.id, pfx)
        end
    end)
end

applyOneThirdWidth("simpleui_hs_", true)

function M.onResume(_content, _ctx)
    return "rebuild"
end

local function getCardHeight(_ctx)
    return Screen:scaleBySize(68)
end

function M.getHeight(ctx)
    return getCardHeight(ctx)
end

function M.build(w, ctx)
    local now = os.time()
    local state = Storage.load(now)
    Engine.tick(state, now)

    local pet = state.pet
    local lang = I18n.resolveLanguage(state.settings and state.settings.language)
    local t = I18n.t
    local sprite_dir = Engine.getSpriteDir(PLUGIN_DIR, state)

    local box_w = w or math.floor((Screen:getWidth() - Size.padding.large * 4) / 3)
    local box_h = getCardHeight(ctx) + ((ctx and ctx.grow_h) or 0)
    local outer_h = Screen:scaleBySize(8)
    local outer_v = Screen:scaleBySize(4)
    local frame_w = math.max(56, box_w - outer_h * 2)
    local frame_h = math.max(44, box_h - outer_v * 2)
    local inner_pad = Screen:scaleBySize(6)
    local border_w = Size.border.thin
    local inner_w = math.max(36, frame_w - inner_pad * 2 - border_w * 2)
    local inner_h = math.max(28, frame_h - inner_pad * 2 - border_w * 2)

    local left_w = math.floor(inner_w / 2)
    local right_w = inner_w - left_w

    local sprite_size = math.max(
        Screen:scaleBySize(24),
        math.min(left_w - Screen:scaleBySize(4), inner_h - Screen:scaleBySize(2))
    )
    local pet_img = ImageWidget:new{
        file = sprite_dir .. Engine.getSpriteName(pet),
        width = sprite_size,
        height = sprite_size,
    }
    local left_half = CenterContainer:new{
        dimen = Geom:new{ w = left_w, h = inner_h },
        pet_img,
    }

    local display_name = (pet.stage == "egg") and t(lang, "stage_egg") or (pet.name or "KindlePet")
    local name_tw = TextWidget:new{
        text = display_name,
        face = Font:getFace("smallinfofont", 13),
        bold = true,
        max_width = math.max(20, right_w - Screen:scaleBySize(4)),
    }

    local indicator_file = Engine.getStatusBadge(pet)
    if not indicator_file and pet.alive and pet.stage ~= "egg" and (pet.poops or 0) > 0 then
        indicator_file = "poop.png"
    end

    local ind_size = Screen:scaleBySize(18)
    local status_widget
    if indicator_file then
        status_widget = ImageWidget:new{
            file = sprite_dir .. indicator_file,
            width = ind_size,
            height = ind_size,
        }
    else
        status_widget = VerticalSpan:new{ width = ind_size }
    end

    local right_half = CenterContainer:new{
        dimen = Geom:new{ w = right_w, h = inner_h },
        VerticalGroup:new{
            align = "center",
            name_tw,
            VerticalSpan:new{ width = Screen:scaleBySize(3) },
            status_widget,
        },
    }

    local card = FrameContainer:new{
        bordersize = border_w,
        radius = Size.radius.default,
        padding = inner_pad,
        background = Blitbuffer.COLOR_WHITE,
        color = Blitbuffer.COLOR_BLACK,
        HorizontalGroup:new{
            align = "center",
            left_half,
            right_half,
        },
    }

    local container = InputContainer:new{
        dimen = Geom:new{ w = box_w, h = box_h },
        CenterContainer:new{
            dimen = Geom:new{ w = box_w, h = box_h },
            card,
        },
    }
    container.ges_events = {
        Tap = {
            GestureRange:new{
                ges = "tap",
                range = function() return container.dimen end,
            },
        },
    }
    function container:onTap()
        UIManager:broadcastEvent(Event:new("OpenKindlePet"))
        return true
    end

    return container
end

local function getSimpleUIServices()
    local ok_reg, Registry = pcall(require, "modules/moduleregistry")
    if not ok_reg or type(Registry) ~= "table" or type(Registry.register) ~= "function" then
        return nil, nil
    end
    local ok_lay, Layout = pcall(require, "infra/sui_layout")
    if not ok_lay or type(Layout) ~= "table" or type(Layout.load) ~= "function" or type(Layout.save) ~= "function" then
        return nil, nil
    end
    return Registry, Layout
end

function M.isAvailable()
    local Registry, Layout = getSimpleUIServices()
    return Registry ~= nil and Layout ~= nil
end

function M.isOnHomeScreen()
    local _, Layout = getSimpleUIServices()
    if not Layout then
        return false
    end
    local ok, layout = pcall(Layout.load)
    if not ok or type(layout) ~= "table" or type(layout.pages) ~= "table" then
        return false
    end
    for _, page in ipairs(layout.pages) do
        if type(page.modules) == "table" then
            for _, entry in ipairs(page.modules) do
                local id = (type(Layout.entryId) == "function") and Layout.entryId(entry)
                    or (type(entry) == "table" and entry.id or entry)
                if id == M.id then
                    return true
                end
            end
        end
    end
    return false
end

function M.setOnHomeScreen(enable)
    local Registry, Layout = getSimpleUIServices()
    if not Registry or not Layout then
        return false
    end
    pcall(Registry.register, M)
    local ok_load, layout = pcall(Layout.load)
    if not ok_load or type(layout) ~= "table" then
        return false
    end
    if type(layout.pages) ~= "table" or #layout.pages == 0 then
        layout.pages = { { id = 1, modules = {} } }
    end

    if enable then
        if not M.isOnHomeScreen() then
            if type(layout.pages[1].modules) ~= "table" then
                layout.pages[1].modules = {}
            end
            table.insert(layout.pages[1].modules, M.id)
        end
        applyOneThirdWidth("simpleui_hs_", false)
    else
        for _, page in ipairs(layout.pages) do
            if type(page.modules) == "table" then
                for i = #page.modules, 1, -1 do
                    local entry = page.modules[i]
                    local id = (type(Layout.entryId) == "function") and Layout.entryId(entry)
                        or (type(entry) == "table" and entry.id or entry)
                    if id == M.id then
                        table.remove(page.modules, i)
                    end
                end
            end
        end
    end

    local ok_save = pcall(Layout.save, layout)
    return ok_save == true
end

return M
