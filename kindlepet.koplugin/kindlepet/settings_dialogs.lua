local Blitbuffer = require("ffi/blitbuffer")
local Button = require("ui/widget/button")
local CenterContainer = require("ui/widget/container/centercontainer")
local Device = require("device")
local Font = require("ui/font")
local FrameContainer = require("ui/widget/container/framecontainer")
local Geom = require("ui/geometry")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local HorizontalSpan = require("ui/widget/horizontalspan")
local InfoMessage = require("ui/widget/infomessage")
local InputDialog = require("ui/widget/inputdialog")
local Size = require("ui/size")
local TextViewer = require("ui/widget/textviewer")
local TextWidget = require("ui/widget/textwidget")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Screen = Device.screen

local ConfirmDialog = require("kindlepet/confirm_dialog")
local Engine = require("kindlepet/engine")
local I18n = require("kindlepet/i18n")
local MemorialDialog = require("kindlepet/memorial_dialog")
local SettingsMenuDialog = require("kindlepet/settings_menu_dialog")
local UIHelpers = require("kindlepet/ui_helpers")
local Updater = require("kindlepet/updater")

local SettingsDialogs = {}

function SettingsDialogs.showSettings(screen)
    screen:pauseAnimation()
    local lang = screen:getLang()
    local t = I18n.t

    local items = {
        {
            icon = "icon_settings.png",
            text = t(lang, "setting_cat_general"),
            callback = function()
                SettingsDialogs.showGeneralSettings(screen)
            end,
        },
        {
            icon = "icon_pet_paw.png",
            text = t(lang, "setting_cat_pet"),
            callback = function()
                SettingsDialogs.showPetSettings(screen)
            end,
        },
        {
            icon = "icon_widgets.png",
            text = t(lang, "setting_cat_widgets"),
            callback = function()
                SettingsDialogs.showWidgetsSettings(screen)
            end,
        },
        {
            icon = "icon_instructions.png",
            text = t(lang, "setting_instructions"),
            callback = function()
                SettingsDialogs.showInstructionsDialog(screen)
            end,
        },
        {
            icon = "icon_evolution.png",
            text = t(lang, "setting_check_updates", Updater.getCurrentVersion(screen.plugin_dir)),
            callback = function()
                SettingsDialogs.runUpdateCheck(screen)
            end,
        },
    }

    local dlg = SettingsMenuDialog:new{
        plugin_dir = screen.plugin_dir,
        sprite_dir = screen.sprite_dir,
        state = screen.state,
        lang = lang,
        title = t(lang, "settings_title"),
        items = items,
        target_dimen = screen.stage_inner_box and screen.stage_inner_box.dimen,
        on_cancel = function()
            screen:resumeAnimation()
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

local function showWidgetToast(screen, text)
    UIManager:show(InfoMessage:new{
        text = text,
        timeout = 2,
        dismiss_callback = function()
            if screen.is_open then
                SettingsDialogs.showWidgetsSettings(screen)
            end
        end,
    })
end

local function buildWidgetToggleItem(screen, lang, spec)
    local t = I18n.t
    local mod = spec.load()
    if not mod then
        return {
            icon = spec.icon,
            text = t(lang, spec.label_key, t(lang, "val_unavailable")),
            callback = function()
                showWidgetToast(screen, t(lang, "widget_not_available", spec.name))
            end,
        }
    end

    local enabled = spec.is_enabled(mod) == true
    local val_label = enabled and t(lang, "val_on") or t(lang, "val_off")
    return {
        icon = spec.icon,
        text = t(lang, spec.label_key, val_label),
        callback = function()
            local ok_call, ok_set, reason = pcall(spec.toggle, mod, not enabled)
            local msg_key
            if ok_call and ok_set then
                msg_key = (not enabled) and spec.msg_added or spec.msg_removed
            elseif spec.msg_reason_map and reason and spec.msg_reason_map[reason] then
                msg_key = spec.msg_reason_map[reason]
            else
                msg_key = spec.msg_failed
            end
            showWidgetToast(screen, t(lang, msg_key))
        end,
    }
end

local WIDGET_INTEGRATIONS = {
    {
        name = "Bookshelf",
        icon = "icon_bookshelf.png",
        label_key = "setting_bookshelf_shelf",
        load = function()
            local ok, Kit = pcall(require, "lib/bookshelf_module_kit")
            if ok and type(Kit) == "table" and Kit.setOnHomeShelf ~= nil and Kit.onHomeShelf ~= nil then
                return Kit
            end
            return nil
        end,
        is_enabled = function(Kit)
            return Kit.onHomeShelf("kindlepet_pet") == true
        end,
        toggle = function(Kit, next_state)
            return Kit.setOnHomeShelf("kindlepet_pet", next_state)
        end,
        msg_added = "bookshelf_shelf_added",
        msg_removed = "bookshelf_shelf_removed",
        msg_failed = "bookshelf_shelf_failed",
    },
    {
        name = "SimpleUI",
        icon = "icon_simpleui.png",
        label_key = "setting_simpleui_home",
        load = function()
            local ok, mod = pcall(require, "kindlepet/simpleui_module")
            if ok and type(mod) == "table" and type(mod.isAvailable) == "function" and mod.isAvailable() then
                return mod
            end
            return nil
        end,
        is_enabled = function(mod)
            return mod.isOnHomeScreen() == true
        end,
        toggle = function(mod, next_state)
            return mod.setOnHomeScreen(next_state)
        end,
        msg_added = "simpleui_home_added",
        msg_removed = "simpleui_home_removed",
        msg_failed = "simpleui_home_failed",
    },
    {
        name = "ZenOS",
        icon = "icon_zenos.png",
        label_key = "setting_zenos_home",
        load = function()
            local ok, mod = pcall(require, "kindlepet/zenos_module")
            if ok and type(mod) == "table" and type(mod.isAvailable) == "function" and mod.isAvailable() then
                return mod
            end
            return nil
        end,
        is_enabled = function(mod)
            return mod.isOnHomeScreen() == true
        end,
        toggle = function(mod, next_state)
            return mod.setOnHomeScreen(next_state)
        end,
        msg_added = "zenos_home_added",
        msg_removed = "zenos_home_removed",
        msg_failed = "zenos_home_failed",
        msg_reason_map = { full = "zenos_home_full" },
    },
}

function SettingsDialogs.showWidgetsSettings(screen)
    screen:pauseAnimation()
    local lang = screen:getLang()
    local t = I18n.t
    local items = {}

    for _, spec in ipairs(WIDGET_INTEGRATIONS) do
        table.insert(items, buildWidgetToggleItem(screen, lang, spec))
    end

    table.insert(items, {
        icon = "arrow_left.png",
        text = t(lang, "btn_back"),
        callback = function()
            SettingsDialogs.showSettings(screen)
        end,
    })

    local dlg = SettingsMenuDialog:new{
        plugin_dir = screen.plugin_dir,
        sprite_dir = screen.sprite_dir,
        state = screen.state,
        lang = lang,
        title = t(lang, "setting_cat_widgets"),
        items = items,
        target_dimen = screen.stage_inner_box and screen.stage_inner_box.dimen,
        on_cancel = function()
            screen:resumeAnimation()
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

function SettingsDialogs.showGeneralSettings(screen)
    screen:pauseAnimation()
    local lang = screen:getLang()
    local t = I18n.t
    local cur_lang_setting = screen.state.settings.language or "es"
    local lang_display
    if cur_lang_setting == "auto" then
        lang_display = t(lang, "lang_name_auto", t(lang, I18n.getLocaleNameKey(lang)))
    else
        lang_display = t(lang, I18n.getLocaleNameKey(cur_lang_setting))
    end

    local anim_enabled = screen.state.settings.animations_enabled ~= false
    local anim_label = anim_enabled and t(lang, "val_on") or t(lang, "val_off")

    local cur_color_mode = screen.state.settings.color_mode or "auto"
    local color_display
    if cur_color_mode == "color" then
        color_display = t(lang, "color_mode_color")
    elseif cur_color_mode == "bw" then
        color_display = t(lang, "color_mode_bw")
    else
        local resolved_col = Engine.isDeviceColorSupported()
            and t(lang, "color_mode_color")
            or t(lang, "color_mode_bw")
        color_display = t(lang, "color_mode_auto", resolved_col)
    end

    local source_label = screen.reading_source == "statistics"
        and t(lang, "source_statistics")
        or t(lang, "source_session")

    local items = {
        {
            icon = "icon_language.png",
            text = t(lang, "setting_lang", lang_display),
            callback = function()
                local next_lang = I18n.nextLanguageSetting(cur_lang_setting)
                screen:mutateAndRefresh(function(state)
                    state.settings.language = next_lang
                    return nil, nil, nil
                end, nil, function()
                    SettingsDialogs.showGeneralSettings(screen)
                end)
            end,
        },
        {
            icon = "icon_color_mode.png",
            text = t(lang, "setting_color_mode", color_display),
            callback = function()
                local next_mode = "color"
                if cur_color_mode == "auto" then
                    next_mode = "color"
                elseif cur_color_mode == "color" then
                    next_mode = "bw"
                else
                    next_mode = "auto"
                end
                screen:mutateAndRefresh(function(state)
                    state.settings.color_mode = next_mode
                    return nil, nil, nil
                end, nil, function()
                    SettingsDialogs.showGeneralSettings(screen)
                end)
            end,
        },
        {
            icon = "badge_sparkle.png",
            text = t(lang, "setting_animations", anim_label),
            callback = function()
                screen:mutateAndRefresh(function(state)
                    state.settings.animations_enabled = not (state.settings.animations_enabled ~= false)
                    return nil, nil, nil
                end, nil, function()
                    SettingsDialogs.showGeneralSettings(screen)
                end)
            end,
        },
        {
            icon = "icon_instructions.png",
            text = t(lang, "setting_source", source_label),
            callback = function()
                SettingsDialogs.showGeneralSettings(screen)
            end,
        },
        {
            icon = "arrow_left.png",
            text = t(lang, "btn_back"),
            callback = function()
                SettingsDialogs.showSettings(screen)
            end,
        },
    }

    local dlg = SettingsMenuDialog:new{
        plugin_dir = screen.plugin_dir,
        sprite_dir = screen.sprite_dir,
        state = screen.state,
        lang = lang,
        title = t(lang, "setting_cat_general"),
        items = items,
        target_dimen = screen.stage_inner_box and screen.stage_inner_box.dimen,
        on_cancel = function()
            screen:resumeAnimation()
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

local function showUpdateResultDialog(screen, text)
    local lang = screen:getLang()
    local t = I18n.t
    local dlg = ConfirmDialog:new{
        title = t(lang, "update_title"),
        text = text,
        ok_text = t(lang, "btn_ok"),
        cancel_text = nil,
        single_button = true,
        icon_file = screen.sprite_dir .. "icon_evolution.png",
        target_dimen = screen.stage_inner_box and screen.stage_inner_box.dimen,
        ok_callback = function()
            if screen.is_open then
                SettingsDialogs.showSettings(screen)
            end
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

function SettingsDialogs.startUpdateInstall(screen, info)
    local lang = screen:getLang()
    local t = I18n.t
    local downloading = InfoMessage:new{
        text = t(lang, "update_downloading", info.latest_version),
        show_icon = false,
    }
    UIManager:show(downloading)
    UIManager:forceRePaint()
    UIManager:scheduleIn(0.1, function()
        local res = Updater.downloadAndInstall(screen.plugin_dir, info.download_url)
        UIManager:close(downloading)
        UIManager:setDirty(screen, "ui")
        if res and res.ok then
            UIManager:askForRestart(t(lang, "update_installed_restart", info.latest_version))
        else
            local err_text
            if res and res.err == "dev_symlink" then
                err_text = t(lang, "update_dev_symlink")
            else
                err_text = t(lang, "update_install_failed", tostring(res and res.err or "error"))
            end
            showUpdateResultDialog(screen, err_text)
        end
    end)
end

function SettingsDialogs.runUpdateCheck(screen)
    local lang = screen:getLang()
    local t = I18n.t
    local function doCheck()
        local checking = InfoMessage:new{
            text = t(lang, "update_checking"),
            show_icon = false,
        }
        UIManager:show(checking)
        UIManager:forceRePaint()
        UIManager:scheduleIn(0.1, function()
            local info = Updater.checkLatest(screen.plugin_dir)
            UIManager:close(checking)
            UIManager:setDirty(screen, "ui")
            if not (info and info.ok) then
                showUpdateResultDialog(screen, t(lang, "update_check_failed", tostring(info and info.err or "error")))
                return
            end

            if not info.has_update then
                showUpdateResultDialog(screen, t(lang, "update_up_to_date", info.current_version))
                return
            end

            local dlg = ConfirmDialog:new{
                title = t(lang, "update_title"),
                text = t(lang, "update_available_body", info.latest_version, info.current_version),
                ok_text = t(lang, "btn_update_now"),
                cancel_text = t(lang, "btn_cancel"),
                icon_file = screen.sprite_dir .. "icon_evolution.png",
                target_dimen = screen.stage_inner_box and screen.stage_inner_box.dimen,
                ok_callback = function()
                    SettingsDialogs.startUpdateInstall(screen, info)
                end,
                cancel_callback = function()
                    if screen.is_open then
                        SettingsDialogs.showSettings(screen)
                    end
                end,
            }
            UIManager:show(dlg)
            UIManager:setDirty(dlg, "ui")
        end)
    end

    local ok_nm, NetworkMgr = pcall(require, "ui/network/manager")
    if ok_nm and NetworkMgr and type(NetworkMgr.runWhenOnline) == "function" then
        NetworkMgr:runWhenOnline(doCheck)
    else
        doCheck()
    end
end

function SettingsDialogs.showPetSettings(screen)
    screen:pauseAnimation()
    local lang = screen:getLang()
    local t = I18n.t
    local items = {}

    local tickets = (screen.state and screen.state.adoption_tickets) or 0
    table.insert(items, {
        icon = "icon_ticket.png",
        text = t(lang, "setting_adoption_tickets", tickets),
        callback = function()
            UIManager:show(ConfirmDialog:new{
                title = t(lang, "adoption_ticket_title"),
                text = t(lang, "adoption_ticket_info", tickets),
                ok_text = t(lang, "btn_ok"),
                cancel_text = nil,
                single_button = true,
                icon_file = screen.sprite_dir .. "icon_ticket.png",
                target_dimen = screen.stage_inner_box and screen.stage_inner_box.dimen,
                ok_callback = function()
                    if screen.is_open then
                        SettingsDialogs.showPetSettings(screen)
                    end
                end,
            })
        end,
    })

    if screen.state.pet.stage ~= "egg" then
        table.insert(items, {
            icon = "icon_pet_paw.png",
            text = t(lang, "setting_rename", screen.state.pet.name),
            callback = function()
                SettingsDialogs.showNameDialog(screen, false)
            end,
        })
    end

    local reset_rem_sec = Engine.getResetCooldownSeconds(screen.state, os.time())
    if reset_rem_sec > 0 then
        local total_mins = math.max(1, math.ceil(reset_rem_sec / 60))
        local hrs = math.floor(total_mins / 60)
        local mins = total_mins % 60
        local wait_str = (hrs > 0) and string.format("%dh %02dm", hrs, mins) or string.format("%dm", mins)
        table.insert(items, {
            icon = "icon_reset.png",
            text = t(lang, "setting_reset_wait", wait_str),
            callback = function()
                UIManager:show(ConfirmDialog:new{
                    title = t(lang, "setting_reset"),
                    text = t(lang, "msg_reset_cooldown", wait_str),
                    ok_text = t(lang, "btn_ok"),
                    cancel_text = nil,
                    single_button = true,
                    icon_file = screen.sprite_dir .. "icon_reset.png",
                    target_dimen = screen.stage_inner_box and screen.stage_inner_box.dimen,
                    ok_callback = function()
                        if screen.is_open then
                            SettingsDialogs.showPetSettings(screen)
                        end
                    end,
                })
            end,
        })
    else
        table.insert(items, {
            icon = "icon_reset.png",
            text = t(lang, "setting_reset"),
            callback = function()
                UIManager:show(ConfirmDialog:new{
                    title = t(lang, "setting_reset"),
                    text = t(lang, "setting_reset_confirm"),
                    ok_text = t(lang, "btn_ok"),
                    cancel_text = t(lang, "btn_cancel"),
                    target_dimen = screen.stage_inner_box and screen.stage_inner_box.dimen,
                    ok_callback = function()
                        screen:startNewEggFlow(true)
                    end,
                    cancel_callback = function()
                        SettingsDialogs.showPetSettings(screen)
                    end,
                })
            end,
        })
    end
    table.insert(items, {
        icon = "arrow_left.png",
        text = t(lang, "btn_back"),
        callback = function()
            SettingsDialogs.showSettings(screen)
        end,
    })

    local dlg = SettingsMenuDialog:new{
        plugin_dir = screen.plugin_dir,
        sprite_dir = screen.sprite_dir,
        state = screen.state,
        lang = lang,
        title = t(lang, "setting_cat_pet"),
        items = items,
        target_dimen = screen.stage_inner_box and screen.stage_inner_box.dimen,
        on_cancel = function()
            screen:resumeAnimation()
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

function SettingsDialogs.showNameDialog(screen, is_hatching, chosen_species)
    screen:pauseAnimation()
    local lang = screen:getLang()
    local t = I18n.t
    local initial_input = is_hatching and "" or (screen.state.pet.name or "")
    local selected_goal = screen.state.settings.daily_goal_minutes or 30
    local confirmed = false
    local dlg
    dlg = InputDialog:new{
        title = t(lang, "name_title"),
        input = initial_input,
        input_hint = t(lang, "name_hint"),
        close_callback = function()
            if not confirmed and screen.is_open then
                UIManager:setDirty(screen, "full")
                screen:resumeAnimation()
            end
        end,
        buttons = {
            {
                {
                    text = t(lang, "btn_cancel"),
                    id = "close",
                    callback = function()
                        UIManager:close(dlg)
                        if screen.is_open then
                            UIManager:setDirty(screen, "full")
                            screen:resumeAnimation()
                        end
                    end,
                },
                {
                    text = t(lang, "btn_ok"),
                    is_enter_default = true,
                    callback = function()
                        confirmed = true
                        local entered = dlg:getInputText()
                        UIManager:close(dlg)
                        screen:mutateAndRefresh(function(state, now)
                            if is_hatching and state.pet.stage == "egg" then
                                local res = Engine.hatchEgg(state, entered, now, chosen_species, selected_goal)
                                if res.ok then
                                    local sp_name = t(lang, Engine.getSpeciesLabelKey(res.species))
                                    return t(lang, "msg_hatched", res.name, sp_name), "happy_talk", "joy"
                                end
                                return nil, nil, nil
                            else
                                local new_name = Engine.renamePet(state, entered)
                                return t(lang, "msg_renamed", new_name), nil, nil
                            end
                        end)
                    end,
                },
            },
        },
    }

    if is_hatching then
        local avail_w = dlg:getAddedWidgetAvailableWidth()
        local gap = Size.padding.small
        local val_w = math.max(Screen:scaleBySize(78), math.floor(avail_w * 0.28))
        local step_w = math.max(Screen:scaleBySize(34), math.floor((avail_w - val_w - gap * 4) / 4))
        local row_h = Screen:scaleBySize(36)
        local border = UIHelpers.STYLE.card_border

        local val_tw = TextWidget:new{
            text = string.format("%d min", selected_goal),
            face = Font:getFace("smallinfofont", 15),
            bold = true,
            fgcolor = Blitbuffer.COLOR_BLACK,
            bgcolor = Blitbuffer.COLOR_WHITE,
            max_width = val_w - Size.padding.small * 2 - border * 2,
        }
        local val_box = FrameContainer:new{
            width = val_w,
            height = row_h,
            background = Blitbuffer.COLOR_WHITE,
            color = Blitbuffer.COLOR_BLACK,
            bordersize = border,
            radius = UIHelpers.STYLE.card_radius,
            padding = 0,
            CenterContainer:new{
                dimen = Geom:new{ w = val_w - border * 2, h = row_h - border * 2 },
                val_tw,
            },
        }
        local function makeStepBtn(delta)
            local lbl = (delta > 0) and ("+" .. tostring(delta)) or tostring(delta)
            return Button:new{
                text = lbl,
                width = step_w,
                bordersize = border,
                radius = UIHelpers.STYLE.card_radius,
                padding_v = Size.padding.small,
                text_font_size = 14,
                show_parent = dlg,
                callback = function()
                    selected_goal = math.max(5, math.min(240, selected_goal + delta))
                    val_tw:setText(string.format("%d min", selected_goal))
                    UIManager:setDirty(dlg, "ui")
                end,
            }
        end
        local goal_row = HorizontalGroup:new{
            align = "center",
            makeStepBtn(-15),
            HorizontalSpan:new{ width = gap },
            makeStepBtn(-5),
            HorizontalSpan:new{ width = gap },
            val_box,
            HorizontalSpan:new{ width = gap },
            makeStepBtn(5),
            HorizontalSpan:new{ width = gap },
            makeStepBtn(15),
        }
        local goal_widget = VerticalGroup:new{
            align = "center",
            VerticalSpan:new{ width = Size.padding.small },
            TextWidget:new{
                text = t(lang, "hatch_goal_label"),
                face = Font:getFace("smallinfofont", 14),
                bold = true,
                fgcolor = Blitbuffer.COLOR_BLACK,
                bgcolor = Blitbuffer.COLOR_WHITE,
                max_width = avail_w,
            },
            VerticalSpan:new{ width = Size.padding.small },
            goal_row,
            VerticalSpan:new{ width = Size.padding.small },
        }
        dlg:addWidget(goal_widget, false, true)
    end

    UIManager:show(dlg)
    dlg:onShowKeyboard()
end

function SettingsDialogs.showInstructionsDialog(screen)
    screen:pauseAnimation()
    local lang = screen:getLang()
    local t = I18n.t
    local title_str = t(lang, "instructions_title")
    local body_str = t(lang, "instructions_body")
    local ok = pcall(function()
        local viewer = TextViewer:new{
            title = title_str,
            text = body_str,
            show_menu = false,
            justified = false,
            close_callback = function()
                screen:resumeAnimation()
            end,
        }
        UIManager:show(viewer)
    end)
    if not ok then
        UIManager:show(InfoMessage:new{
            text = title_str .. "\n\n" .. body_str,
            dismiss_callback = function()
                screen:resumeAnimation()
            end,
        })
    end
end

function SettingsDialogs.showMemorialDialog(screen)
    screen:pauseAnimation()
    local dlg = MemorialDialog:new{
        plugin_dir = screen.plugin_dir,
        sprite_dir = screen.sprite_dir,
        state = screen.state,
        lang = screen:getLang(),
        target_dimen = screen.stage_inner_box and screen.stage_inner_box.dimen,
        on_close = function()
            if screen.is_open then
                screen:resumeAnimation()
            end
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
end

return SettingsDialogs
