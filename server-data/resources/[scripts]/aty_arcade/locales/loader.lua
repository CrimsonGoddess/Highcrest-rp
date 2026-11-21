-- Selects the active language (Config.General.Language) and defines `_L`.
-- Keys missing from the selected language fall back to 'en' (metatable), and a key missing
-- from both is returned as '[key]' so the gap shows on screen instead of raising an error.
-- For a new language: add locales/<lang>.lua and list it in fxmanifest.lua.

local base = Locales['en'] or {}

Locale = base
CurrentLocale = 'en'

---@param lang string|nil
---@return string the language that is active
function SetLocale(lang)
    local chosen = Locales[lang]

    if chosen and chosen ~= base then
        Locale = setmetatable(chosen, { __index = base })
        CurrentLocale = lang
    else
        Locale = base
        CurrentLocale = 'en'
    end

    return CurrentLocale
end

SetLocale((Config and Config.General and Config.General.Language) or 'en')

--- Translated text with `{name}` placeholders replaced from `vars`.
---@param key string
---@param vars table|nil
---@return string
function _L(key, vars)
    local text = Locale[key]
    if text == nil then return '[' .. tostring(key) .. ']' end
    if vars == nil then return text end

    return (text:gsub('{([%w_]+)}', function(name)
        local value = vars[name]
        if value == nil then return nil end -- leave the placeholder untouched
        return tostring(value)
    end))
end

--- Every string of the active language (en fallback merged in) as a plain table.
--- The client sends it to the NUI once (`locale:set`); metatable fallbacks would not survive JSON.
---@return table<string, string>
function GetLocaleStrings()
    local out = {}
    for key, text in pairs(base) do out[key] = text end
    for key, text in pairs(Locale) do out[key] = text end
    return out
end
