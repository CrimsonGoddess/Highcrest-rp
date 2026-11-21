if not Locales then Locales = {} end
if not LocalesUI then LocalesUI = {} end

function _L(text, ...)
    local locale = Config.Locale or "en"
    local str = Locales[locale] and Locales[locale][text] or text
    return string.format(str, ...)
end