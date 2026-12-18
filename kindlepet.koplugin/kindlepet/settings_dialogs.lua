local InfoMessage = require("ui/widget/infomessage")
local InputDialog = require("ui/widget/inputdialog")
local TextViewer = require("ui/widget/textviewer")
local UIManager = require("ui/uimanager")

local ConfirmDialog = require("kindlepet/confirm_dialog")
local Engine = require("kindlepet/engine")
local GoalPickerDialog = require("kindlepet/goal_picker_dialog")
local I18n = require("kindlepet/i18n")
local MemorialDialog = require("kindlepet/memorial_dialog")
local SettingsMenuDialog = require("kindlepet/settings_menu_dialog")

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
    }

    local ok_kit, Kit = pcall(require, "lib/bookshelf_module_kit")
    local has_bookshelf_shelf = ok_kit and type(Kit) == "table" and Kit.setOnHomeShelf ~= nil and Kit.onHomeShelf ~= nil
    if has_bookshelf_shelf then
        local is_on_shelf = Kit.onHomeShelf("kindlepet_pet") == true
        local shelf_val_label = is_on_shelf and t(lang, "val_on") or t(lang, "val_off")
        table.insert(items, {
            icon = "icon_bookshelf.png",
            text = t(lang, "setting_bookshelf_shelf", shelf_val_label),
            callback = function()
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
        table.insert(items, {
            icon = "icon_simpleui.png",
            text = t(lang, "setting_simpleui_home", sui_val_label),
            callback = function()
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
        })
    end

    table.insert(items, {
        icon = "icon_instructions.png",
        text = t(lang, "setting_instructions"),
        callback = function()
            SettingsDialogs.showInstructionsDialog(screen)
        end,
    })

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
            icon = "icon_goal.png",
            text = t(lang, "setting_goal", screen.state.settings.daily_goal_minutes or 30),
            callback = function()
                SettingsDialogs.showGoalSpinDialog(screen)
            end,
        },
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
                                local res = Engine.hatchEgg(state, entered, now, chosen_species)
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
    UIManager:show(dlg)
    dlg:onShowKeyboard()
end

function SettingsDialogs.showGoalSpinDialog(screen)
    screen:pauseAnimation()
    local lang = screen:getLang()
    local t = I18n.t
    local dlg = GoalPickerDialog:new{
        title = t(lang, "setting_goal_title"),
        info_text = t(lang, "setting_goal_info"),
        value = screen.state.settings.daily_goal_minutes or 30,
        value_min = 5,
        value_max = 240,
        ok_text = t(lang, "btn_ok"),
        cancel_text = t(lang, "btn_cancel"),
        target_dimen = screen.stage_inner_box and screen.stage_inner_box.dimen,
        on_confirm = function(new_goal)
            screen:mutateAndRefresh(function(state)
                state.settings.daily_goal_minutes = new_goal
                return nil, nil, nil
            end, nil, function()
                if screen.is_open then
                    SettingsDialogs.showGeneralSettings(screen)
                end
            end)
        end,
        on_cancel = function()
            if screen.is_open then
                SettingsDialogs.showGeneralSettings(screen)
            end
        end,
    }
    UIManager:show(dlg)
    UIManager:setDirty(dlg, "ui")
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
