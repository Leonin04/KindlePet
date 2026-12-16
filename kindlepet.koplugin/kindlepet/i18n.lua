local I18n = {}

I18n.SUPPORTED_LOCALES = { "es", "en", "fr", "it", "pt" }

I18n.LOCALE_NAMES = {
    es = "lang_name_es",
    en = "lang_name_en",
    fr = "lang_name_fr",
    it = "lang_name_it",
    pt = "lang_name_pt",
}

local SCRIPT_DIR = (debug.getinfo(1, "S").source:match("^@(.*/)") or "")

local function loadLocale(code)
    local mod_name = "kindlepet/locales/" .. code
    if package.loaded[mod_name] then
        return package.loaded[mod_name]
    end
    local ok, mod = pcall(require, mod_name)
    if ok and mod then
        return mod
    end
    mod = assert(dofile(SCRIPT_DIR .. "locales/" .. code .. ".lua"))
    package.loaded[mod_name] = mod
    return mod
end

local STRINGS = {}
for _, code in ipairs(I18n.SUPPORTED_LOCALES) do
    STRINGS[code] = loadLocale(code)
end

function I18n.isSupported(code)
    return STRINGS[code] ~= nil
end

function I18n.getLocaleNameKey(code)
    return I18n.LOCALE_NAMES[code] or "lang_name_es"
end

function I18n.nextLanguageSetting(current)
    for idx, code in ipairs(I18n.SUPPORTED_LOCALES) do
        if current == code then
            if idx < #I18n.SUPPORTED_LOCALES then
                return I18n.SUPPORTED_LOCALES[idx + 1]
            end
            return "auto"
        end
    end
    return I18n.SUPPORTED_LOCALES[1]
end

function I18n.resolveLanguage(setting)
    if STRINGS[setting] then
        return setting
    end
    if setting == "auto" and G_reader_settings then
        local ok, ko_lang = pcall(function()
            return G_reader_settings:readSetting("language")
        end)
        if ok and type(ko_lang) == "string" and ko_lang ~= "" then
            local lower = ko_lang:lower():gsub("-", "_")
            if STRINGS[lower] then
                return lower
            end
            local prefix = lower:sub(1, 2)
            if STRINGS[prefix] then
                return prefix
            end
            return "en"
        end
    end
    return "es"
end

function I18n.t(lang, key, ...)
    local dict = STRINGS[lang] or STRINGS.es
    local template = dict[key] or STRINGS.es[key] or key
    if select("#", ...) > 0 then
        local ok, formatted = pcall(string.format, template, ...)
        if ok then
            return formatted
        end
    end
    return template
end

return I18n
