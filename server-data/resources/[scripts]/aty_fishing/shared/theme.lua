-- Turns Config.Theme into the shape the interface expects.
--
-- The stylesheet stores colours as bare "r, g, b" triples so the same variable
-- can serve both rgb(var(--x)) and rgba(var(--x), 0.4). Config takes plain hex
-- because that is what a colour picker hands you.

local DEFAULTS = {
    Primary   = "105, 255, 236",
    Secondary = "123, 255, 105",
    Surface   = "21, 21, 25",
    Muted     = "108, 108, 108",
    Text      = "255, 255, 255",
    Success   = "80, 220, 120",
    Danger    = "255, 80, 80",
    Warning   = "255, 200, 80",
}

-- CSS custom property each config key maps to
local CSS_VARS = {
    Primary   = "primary",
    Secondary = "secondary",
    Surface   = "surface",
    Muted     = "muted",
    Text      = "text",
    Success   = "success",
    Danger    = "danger",
    Warning   = "warning",
}

--- "#69FFEC" / "69FFEC" / "105, 255, 236" -> "105, 255, 236", or nil if unusable
local function toRgbTriple(value)
    if type(value) ~= "string" then return nil end

    local hex = value:gsub("%s", ""):gsub("^#", "")

    if hex:len() == 3 and hex:match("^%x%x%x$") then
        -- #abc -> #aabbcc
        hex = hex:sub(1, 1):rep(2) .. hex:sub(2, 2):rep(2) .. hex:sub(3, 3):rep(2)
    end

    if hex:len() == 6 and hex:match("^%x+$") then
        return ("%d, %d, %d"):format(
            tonumber(hex:sub(1, 2), 16),
            tonumber(hex:sub(3, 4), 16),
            tonumber(hex:sub(5, 6), 16)
        )
    end

    -- already an "r, g, b" triple
    local r, g, b = value:match("^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*$")
    if r then
        r, g, b = tonumber(r), tonumber(g), tonumber(b)
        if r <= 255 and g <= 255 and b <= 255 then
            return ("%d, %d, %d"):format(r, g, b)
        end
    end

    return nil
end

--- @return table CSS variable name -> "r, g, b"
function GetThemeVars()
    local theme = Config.Theme or {}
    local out = {}

    for key, cssVar in pairs(CSS_VARS) do
        local parsed = toRgbTriple(theme[key])

        if not parsed then
            if theme[key] ~= nil then
                print(("^3[aty_fishing] Config.Theme.%s ('%s') is not a colour; falling back to the default.^7")
                    :format(key, tostring(theme[key])))
            end
            parsed = DEFAULTS[key]
        end

        out[cssVar] = parsed
    end

    return out
end
