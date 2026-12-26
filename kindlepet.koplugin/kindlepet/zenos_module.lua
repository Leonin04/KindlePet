local SCRIPT_DIR = (debug.getinfo(1, "S").source:match("^@(.*/)") or "")
local PLUGIN_DIR = SCRIPT_DIR:gsub("/kindlepet/?$", "") .. "/"

local UIManager = require("ui/uimanager")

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

M.tab_id = "ct_kindlepet"
local MAX_NAVBAR_TABS = 7

local function getConfigManager()
    local cm = package.loaded["config/manager"]
    if type(cm) == "table" and type(cm.get) == "function" then
        return cm
    end
    local ok, mod = pcall(require, "config/manager")
    if ok and type(mod) == "table" and type(mod.get) == "function" then
        return mod
    end
    return nil
end

local function getZenConfig()
    local cm = getConfigManager()
    if cm then
        local ok, cfg = pcall(cm.get)
        if ok and type(cfg) == "table" then
            return cfg, cm
        end
    end
    local p = rawget(_G, "__ZEN_UI_PLUGIN")
    if type(p) == "table" and type(p.config) == "table" then
        return p.config, cm
    end
    return nil, cm
end

local function getNavbarConfig(cfg)
    if type(cfg) ~= "table" then
        return nil
    end
    local features = cfg.features
    if type(features) ~= "table" or features.navbar ~= true then
        return nil
    end
    if type(cfg.navbar) ~= "table" then
        return nil
    end
    return cfg.navbar
end

local function getPetTabVisuals()
    local now = os.time()
    local state = Storage.load(now)
    Engine.tick(state, now)
    local pet = state.pet
    local lang = I18n.resolveLanguage(state.settings and state.settings.language)
    local sprite_dir = Engine.getSpriteDir(PLUGIN_DIR, state)
    local icon = sprite_dir .. Engine.getSpriteName(pet)
    local label
    if pet.stage == "egg" then
        label = I18n.t(lang, "stage_egg")
    elseif pet.name and pet.name ~= "" then
        label = pet.name
    else
        label = "KindlePet"
    end
    return label, icon
end

local function reinjectNavbars()
    local fn = rawget(_G, "__ZEN_UI_REINJECT_NAVBARS")
        or rawget(_G, "__ZEN_UI_REINJECT_FM_NAVBAR")
    if type(fn) ~= "function" then
        return
    end
    if UIManager and type(UIManager.scheduleIn) == "function" then
        UIManager:scheduleIn(0, function()
            pcall(fn)
        end)
    else
        pcall(fn)
    end
end

local function saveZenConfig(cfg, cm)
    if cm and type(cm.save) == "function" and type(cfg) == "table" then
        local ok, saved = pcall(cm.save, cfg)
        if ok and saved ~= false then
            return true
        end
    end
    local p = rawget(_G, "__ZEN_UI_PLUGIN")
    if type(p) == "table" and type(p.saveConfig) == "function" then
        local ok = pcall(p.saveConfig, p)
        return ok
    end
    return false
end

local function findCustomTab(nav)
    if type(nav.custom_tabs) ~= "table" then
        return nil, nil
    end
    for idx, ct in ipairs(nav.custom_tabs) do
        if type(ct) == "table" and ct.id == M.tab_id then
            return ct, idx
        end
    end
    return nil, nil
end

function M.isAvailable()
    local cfg = getZenConfig()
    return getNavbarConfig(cfg) ~= nil
end

function M.isOnHomeScreen()
    local cfg = getZenConfig()
    local nav = getNavbarConfig(cfg)
    if not nav then
        return false
    end
    if type(nav.show_tabs) ~= "table" or nav.show_tabs[M.tab_id] ~= true then
        return false
    end
    local ct = findCustomTab(nav)
    return ct ~= nil
end

function M.refreshHome()
    local cfg, cm = getZenConfig()
    local nav = getNavbarConfig(cfg)
    if not nav then
        return
    end
    if type(nav.show_tabs) ~= "table" or nav.show_tabs[M.tab_id] ~= true then
        return
    end
    local ct = findCustomTab(nav)
    if not ct then
        return
    end
    local label, icon = getPetTabVisuals()
    if ct.label ~= label or ct.icon ~= icon then
        ct.label = label
        ct.icon = icon
        saveZenConfig(cfg, cm)
        reinjectNavbars()
    end
end

local function countOtherEnabledTabs(nav)
    local enabled_count = 0
    local seen = {}
    for _, id in ipairs(nav.tab_order) do
        if id ~= M.tab_id and not seen[id] and nav.show_tabs[id] == true then
            seen[id] = true
            enabled_count = enabled_count + 1
        end
    end
    return enabled_count
end

local function enableTab(nav)
    if countOtherEnabledTabs(nav) >= MAX_NAVBAR_TABS then
        return false, "full"
    end

    local label, icon = getPetTabVisuals()
    local ct = findCustomTab(nav)
    if ct then
        ct.type = "action"
        ct.action = { kindlepet_open = true }
        ct.label = label
        ct.icon = icon
    else
        table.insert(nav.custom_tabs, {
            id = M.tab_id,
            type = "action",
            action = { kindlepet_open = true },
            label = label,
            icon = icon,
        })
    end

    nav.show_tabs[M.tab_id] = true
    for _, id in ipairs(nav.tab_order) do
        if id == M.tab_id then
            return true
        end
    end
    table.insert(nav.tab_order, M.tab_id)
    return true
end

local function disableTab(nav)
    for i = #nav.custom_tabs, 1, -1 do
        local ct = nav.custom_tabs[i]
        if type(ct) == "table" and ct.id == M.tab_id then
            table.remove(nav.custom_tabs, i)
        end
    end
    nav.show_tabs[M.tab_id] = nil
    for i = #nav.tab_order, 1, -1 do
        if nav.tab_order[i] == M.tab_id then
            table.remove(nav.tab_order, i)
        end
    end
end

function M.register()
    if not M.isAvailable() then
        return false
    end
    if M.isOnHomeScreen() then
        M.refreshHome()
    end
    return true
end

function M.setOnHomeScreen(enable)
    local cfg, cm = getZenConfig()
    local nav = getNavbarConfig(cfg)
    if not cfg or not nav then
        return false, "failed"
    end

    if type(nav.custom_tabs) ~= "table" then
        nav.custom_tabs = {}
    end
    if type(nav.show_tabs) ~= "table" then
        nav.show_tabs = {}
    end
    if type(nav.tab_order) ~= "table" then
        nav.tab_order = {}
    end

    if enable then
        local ok, reason = enableTab(nav)
        if not ok then
            return false, reason
        end
    else
        disableTab(nav)
    end

    if not saveZenConfig(cfg, cm) then
        return false, "failed"
    end
    reinjectNavbars()
    return true
end

return M
