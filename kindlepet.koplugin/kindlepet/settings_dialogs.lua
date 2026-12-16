local ButtonDialog = require("ui/widget/buttondialog")
local ConfirmBox = require("ui/widget/confirmbox")
local InfoMessage = require("ui/widget/infomessage")
local InputDialog = require("ui/widget/inputdialog")
local SpinWidget = require("ui/widget/spinwidget")
local TextViewer = require("ui/widget/textviewer")
local UIManager = require("ui/uimanager")

local Engine = require("kindlepet/engine")
local GoalPopup = require("kindlepet/goal_popup")
local I18n = require("kindlepet/i18n")

local SettingsDialogs = {}

function SettingsDialogs.showSettings(screen)
    screen:pauseAnimation()
    local lang = screen:getLang()
    local t = I18n.t

    local dlg
    local settings_buttons = {
        {
            {
                text = t(lang, "setting_cat_general"),
                callback = function()
                    UIManager:close(dlg)
                    SettingsDialogs.showGeneralSettings(screen)
                end,
            },
        },
        {
            {
                text = t(lang, "setting_cat_pet"),
                callback = function()
                    UIManager:close(dlg)
                    SettingsDialogs.showPetSettings(screen)
                end,
            },
        },
    }

    local ok_kit, Kit = pcall(require, "lib/bookshelf_module_kit")
    local has_bookshelf_shelf = ok_kit and type(Kit) == "table" and Kit.setOnHomeShelf ~= nil and Kit.onHomeShelf ~= nil
    if has_bookshelf_shelf then
        local is_on_shelf = Kit.onHomeShelf("kindlepet_pet") == true
        local shelf_val_label = is_on_shelf and t(lang, "val_on") or t(lang, "val_off")
        table.insert(settings_buttons, {
            {
                text = t(lang, "setting_bookshelf_shelf", shelf_val_label),
                callback = function()
                    UIManager:close(dlg)
                    local ok_call, ok_set = pcall(Kit.setOnHomeShelf, "kindlepet_pet", not is_on_shelf)
                    local msg_key
                    if ok_call and ok_set then
                        msg_key = (not is_on_shelf) and "bookshelf_shelf_added" or "bookshelf_shelf_removed"
                    else
                        msg_key = "bookshelf_shelf_failed"
                    end
                    UIManager:show(InfoMessage:new{
                        text = t(lang, msg_key),
                        timeout = 2,
                        dismiss_callback = function()
                            if screen.is_open then
                                SettingsDialogs.showSettings(screen)
                            end
                        end,
                    })
                end,
            },
        })
    end

    local ok_sui, SimpleUIModule = pcall(require, "kindlepet/simpleui_module")
    local has_simpleui = ok_sui
        and type(SimpleUIModule) == "table"
        and type(SimpleUIModule.isAvailable) == "function"
        and SimpleUIModule.isAvailable()
    if has_simpleui then
        local is_on_sui = SimpleUIModule.isOnHomeScreen() == true
        local sui_val_label = is_on_sui and t(lang, "val_on") or t(lang, "val_off")
        table.insert(settings_buttons, {
            {
                text = t(lang, "setting_simpleui_home", sui_val_label),
                callback = function()
                    UIManager:close(dlg)
                    local ok_call, ok_set = pcall(SimpleUIModule.setOnHomeScreen, not is_on_sui)
                    local msg_key
                    if ok_call and ok_set then
                        msg_key = (not is_on_sui) and "simpleui_home_added" or "simpleui_home_removed"
                    else
                        msg_key = "simpleui_home_failed"
                    end
                    UIManager:show(InfoMessage:new{
                        text = t(lang, msg_key),
                        timeout = 2,
                        dismiss_callback = function()
                            if screen.is_open then
                                SettingsDialogs.showSettings(screen)
                            end
                        end,
                    })
                end,
            },
        })
    end

    table.insert(settings_buttons, {
        {
            text = t(lang, "setting_instructions"),
            callback = function()
                UIManager:close(dlg)
                SettingsDialogs.showInstructionsDialog(screen)
            end,
        },
    })
    table.insert(settings_buttons, {
        {
            text = t(lang, "btn_close"),
            callback = function()
                UIManager:close(dlg)
                screen:resumeAnimation()
            end,
        },
    })

    dlg = ButtonDialog:new{
        title = t(lang, "settings_title"),
        tap_close_callback = function()
            screen:resumeAnimation()
        end,
        buttons = settings_buttons,
    }
    UIManager:show(dlg)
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

    local dlg
    local buttons = {
        {
            {
                text = t(lang, "setting_goal", screen.state.settings.daily_goal_minutes or 30),
                callback = function()
                    UIManager:close(dlg)
                    SettingsDialogs.showGoalSpinDialog(screen)
                end,
            },
        },
        {
            {
                text = t(lang, "setting_lang", lang_display),
                callback = function()
                    UIManager:close(dlg)
                    local next_lang = I18n.nextLanguageSetting(cur_lang_setting)
                    screen:mutateAndRefresh(function(state)
                        state.settings.language = next_lang
                        return nil, nil, nil
                    end, nil, function()
                        SettingsDialogs.showGeneralSettings(screen)
                    end)
                end,
            },
        },
        {
            {
                text = t(lang, "setting_color_mode", color_display),
                callback = function()
                    UIManager:close(dlg)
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
        },
        {
            {
                text = t(lang, "setting_animations", anim_label),
                callback = function()
                    UIManager:close(dlg)
                    screen:mutateAndRefresh(function(state)
                        state.settings.animations_enabled = not (state.settings.animations_enabled ~= false)
                        return nil, nil, nil
                    end, nil, function()
                        SettingsDialogs.showGeneralSettings(screen)
                    end)
                end,
            },
        },
        {
            {
                text = t(lang, "setting_test_popup"),
                callback = function()
                    UIManager:close(dlg)
                    SettingsDialogs.previewGoalPopup(screen)
                end,
            },
        },
        {
            {
                text = t(lang, "setting_source", source_label),
                callback = function()
                    UIManager:close(dlg)
                    SettingsDialogs.showGeneralSettings(screen)
                end,
            },
        },
        {
            {
                text = t(lang, "btn_back"),
                callback = function()
                    UIManager:close(dlg)
                    SettingsDialogs.showSettings(screen)
                end,
            },
        },
    }

    dlg = ButtonDialog:new{
        title = t(lang, "setting_cat_general"),
        tap_close_callback = function()
            screen:resumeAnimation()
        end,
        buttons = buttons,
    }
    UIManager:show(dlg)
end

function SettingsDialogs.showPetSettings(screen)
    screen:pauseAnimation()
    local lang = screen:getLang()
    local t = I18n.t
    local dlg
    local buttons = {}

    if screen.state.pet.stage ~= "egg" then
        table.insert(buttons, {
            {
                text = t(lang, "setting_rename", screen.state.pet.name),
                callback = function()
                    UIManager:close(dlg)
                    SettingsDialogs.showNameDialog(screen, false)
                end,
            },
        })
    end

    local reset_rem_sec = Engine.getResetCooldownSeconds(screen.state, os.time())
    if reset_rem_sec > 0 then
        local total_mins = math.max(1, math.ceil(reset_rem_sec / 60))
        local hrs = math.floor(total_mins / 60)
        local mins = total_mins % 60
        local wait_str = (hrs > 0) and string.format("%dh %02dm", hrs, mins) or string.format("%dm", mins)
        table.insert(buttons, {
            {
                text = t(lang, "setting_reset_wait", wait_str),
                callback = function()
                    UIManager:close(dlg)
                    UIManager:show(InfoMessage:new{
                        text = t(lang, "msg_reset_cooldown", wait_str),
                        dismiss_callback = function()
                            if screen.is_open then
                                SettingsDialogs.showPetSettings(screen)
                            end
                        end,
                    })
                end,
            },
        })
    else
        table.insert(buttons, {
            {
                text = t(lang, "setting_reset"),
                callback = function()
                    UIManager:close(dlg)
                    UIManager:show(ConfirmBox:new{
                        text = t(lang, "setting_reset_confirm"),
                        ok_text = t(lang, "btn_ok"),
                        cancel_text = t(lang, "btn_cancel"),
                        ok_callback = function()
                            screen:startNewEggFlow(true)
                        end,
                        cancel_callback = function()
                            SettingsDialogs.showPetSettings(screen)
                        end,
                    })
                end,
            },
        })
    end
    table.insert(buttons, {
        {
            text = t(lang, "btn_back"),
            callback = function()
                UIManager:close(dlg)
                SettingsDialogs.showSettings(screen)
            end,
        },
    })

    dlg = ButtonDialog:new{
        title = t(lang, "setting_cat_pet"),
        tap_close_callback = function()
            screen:resumeAnimation()
        end,
        buttons = buttons,
    }
    UIManager:show(dlg)
end

function SettingsDialogs.showNameDialog(screen, is_hatching)
    screen:pauseAnimation()
    local lang = screen:getLang()
    local t = I18n.t
    local initial_input = is_hatching and "" or (screen.state.pet.name or "")
    local dlg
    dlg = InputDialog:new{
        title = t(lang, "name_title"),
        input = initial_input,
        input_hint = t(lang, "name_hint"),
        buttons = {
            {
                {
                    text = t(lang, "btn_cancel"),
                    id = "close",
                    callback = function()
                        UIManager:close(dlg)
                        screen:resumeAnimation()
                    end,
                },
                {
                    text = t(lang, "btn_ok"),
                    is_enter_default = true,
                    callback = function()
                        local entered = dlg:getInputText()
                        UIManager:close(dlg)
                        screen:mutateAndRefresh(function(state, now)
                            if is_hatching and state.pet.stage == "egg" then
                                local res = Engine.hatchEgg(state, entered, now)
                                local sp_name = t(lang, Engine.getSpeciesLabelKey(res.species))
                                return t(lang, "msg_hatched", res.name, sp_name), "happy_talk", "joy"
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
    UIManager:show(dlg)
    dlg:onShowKeyboard()
end

function SettingsDialogs.showGoalSpinDialog(screen)
    screen:pauseAnimation()
    local lang = screen:getLang()
    local t = I18n.t
    local spin = SpinWidget:new{
        title_text = t(lang, "setting_goal_title"),
        info_text = t(lang, "setting_goal_info"),
        value = screen.state.settings.daily_goal_minutes or 30,
        value_min = 5,
        value_max = 240,
        value_step = 5,
        value_hold_step = 15,
        ok_text = t(lang, "btn_ok"),
        cancel_text = t(lang, "btn_cancel"),
        callback = function(spin_widget)
            local new_goal = spin_widget.value
            screen:mutateAndRefresh(function(state)
                state.settings.daily_goal_minutes = new_goal
                return nil, nil, nil
            end)
        end,
        cancel_callback = function()
            screen:resumeAnimation()
        end,
    }
    UIManager:show(spin)
end

function SettingsDialogs.previewGoalPopup(screen)
    screen:pauseAnimation()
    local lang = screen:getLang()
    local sample_foods = I18n.t(lang, "food_apple") .. " x1, " .. I18n.t(lang, "food_onigiri") .. " x1"
    local streak = (screen.state and screen.state.reading and screen.state.reading.streak_days) or 0
    local streak_days = streak > 0 and streak or 3
    local streak_text = I18n.t(lang, "goal_popup_streak", streak_days, I18n.t(lang, "food_cake"))
    pcall(function()
        local popup = GoalPopup:new{
            plugin_dir = screen.plugin_dir,
            sprite_dir = screen.sprite_dir,
            state = screen.state,
            pet = screen.state.pet,
            title = I18n.t(lang, "goal_popup_title"),
            subtitle = I18n.t(lang, "goal_popup_foods", sample_foods),
            streak_text = streak_text,
            timeout = 5,
        }
        UIManager:show(popup)
    end)
    screen:resumeAnimation()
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
    local lang = screen:getLang()
    local t = I18n.t
    local memorial = screen.state.memorial or {}
    if #memorial == 0 then
        UIManager:show(InfoMessage:new{
            text = t(lang, "memorial_empty"),
            dismiss_callback = function()
                screen:resumeAnimation()
            end,
        })
        return
    end

    local lines = { t(lang, "memorial_title"), "" }
    for _, entry in ipairs(memorial) do
        local stage_key = Engine.getStageLabelKey({
            alive = true,
            stage = entry.stage or "baby",
        })
        local stage_label = t(lang, stage_key)
        local descriptor = stage_label
        if entry.species then
            descriptor = t(
                lang,
                "header_species_stage",
                t(lang, Engine.getSpeciesLabelKey(entry.species)),
                stage_label
            )
        end
        local date_str = os.date("%Y-%m-%d", entry.died_at or os.time())
        table.insert(lines, t(
            lang,
            "memorial_entry",
            entry.name or "Mochi",
            descriptor,
            entry.age_days or 0,
            entry.reading_minutes or 0,
            date_str
        ))
    end

    UIManager:show(InfoMessage:new{
        text = table.concat(lines, "\n"),
        dismiss_callback = function()
            screen:resumeAnimation()
        end,
    })
end

return SettingsDialogs
