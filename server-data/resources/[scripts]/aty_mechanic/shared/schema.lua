--[[
    Build model (schema v1) — the single source of truth for what the mechanic owns on a vehicle.

    build = {
      v       = 1,
      mods    = { ["0"] = int, ... },        -- mod type -> index, -1 = stock
      toggles = { turbo = bool },
      paint   = {
        primary   = { type = 0..5, rgb = { r, g, b } },
        secondary = { type = 0..5, rgb = { r, g, b } },
        pearl     = int,                    -- GTA colour index
        wheel = int, interior = int, dashboard = int,   -- GTA colour indices too
      },
      wheels     = { type = 0..12, front = int, rear = int|nil },
      windowTint = int,
      roofLivery = -1..30,
      extras     = { ["0".."12"] = bool },     -- true = on
      intake     = 0..3, nitro = 0..3,          -- our own parts (stored under props.atyMech); nitro 3 = race (illegal)
      ecuUnlock  = 0 | 1                        -- unlocked ECU (illegal, shared/ecu.lua)
      tyres      = 0..2 (stock / custom / drift)
      engineSound = 0..n (Config.EngineSounds index), antilag = 0 | 1, handling = 0..2 (stock / grip / drift)
      launch     = 0 | 1, airsusp = 0 | 1       -- launch control, air suspension (client/drivemods.lua, client/stance.lua)
      gearbox    = 0 | 1                        -- manual (sequential) gearbox kit (client/gearbox.lua)
      plateText  = string | nil                 -- a bought plate text not settled yet (server/plates.lua); never in props
      stance     = { cf, cr = camber °, tf, tr = track mm, h = lowering mm }   -- 'tune' values, every key optional
      ecu        = { b = boost %, t = ignition °, f = fuel mixture % }         -- 'tune' values (shared/ecu.lua)
      wheelFit   = { w = width %, s = size % }
      plateIndex = 0..12,
      lights     = { xenon = bool, xenonColor = -1..12, neon = { l, r, f, b }, neonColor = { r, g, b },
                     smoke = bool, smokeColor = { r, g, b } },     -- every key optional
    }

    Unknown keys are dropped, numbers are clamped. The same file runs on client and server, so the
    menu, the live preview and the server's persistent copy can never disagree on the shape.
]]
Schema = {}
Schema.VERSION = 1

-- mod type -> aty_lib props key
Schema.MOD_PROPS = {
    [0] = 'modSpoilers', [1] = 'modFrontBumper', [2] = 'modRearBumper', [3] = 'modSideSkirt', [4] = 'modExhaust',
    [5] = 'modFrame', [6] = 'modGrille', [7] = 'modHood', [8] = 'modFender', [9] = 'modRightFender', [10] = 'modRoof',
    [11] = 'modEngine', [12] = 'modBrakes', [13] = 'modTransmission', [14] = 'modHorns', [15] = 'modSuspension',
    [16] = 'modArmor', [25] = 'modPlateHolder', [26] = 'modVanityPlate', [27] = 'modTrimA', [28] = 'modOrnaments',
    [29] = 'modDashboard', [30] = 'modDial', [31] = 'modDoorSpeaker', [32] = 'modSeats', [33] = 'modSteeringWheel',
    [34] = 'modShifterLeavers', [35] = 'modAPlate', [36] = 'modSpeakers', [37] = 'modTrunk', [38] = 'modHydrolic',
    [39] = 'modEngineBlock', [40] = 'modAirFilter', [41] = 'modStruts', [42] = 'modArchCover', [43] = 'modAerials',
    [44] = 'modTrimB', [45] = 'modTank', [46] = 'modWindows', [48] = 'modLivery',
}

local MAX_INDEX = 250

--- 'tune' values for a build field, clamped and rounded to the category's params; nil when all stock.
function Schema.TuneClean(field, t)
    if type(t) ~= 'table' then return nil end
    local cat
    for _, c in ipairs(Config.Categories) do if c.type == 'tune' and c.field == field then cat = c break end end
    if not cat then return nil end
    local out
    for _, p in ipairs(cat.params) do
        local v = tonumber(t[p.key])
        if v and v == v then
            v = math.floor(math.max(p.min, math.min(p.max, v)) / p.step + 0.5) * p.step
            v = math.floor(v * 100 + 0.5) / 100
            if v ~= 0 then out = out or {}; out[p.key] = v end
        end
    end
    return out
end

function Schema.Empty()
    return { v = Schema.VERSION, mods = {}, toggles = {}, paint = {} }
end

local function int(v, min, max, default)
    v = tonumber(v)
    if not v or v ~= v then return default end
    v = math.floor(v)
    if v < min or v > max then return default end
    return v
end

local function rgb(t)
    if type(t) ~= 'table' then return nil end
    local r, g, b = int(t[1] or t.r, 0, 255), int(t[2] or t.g, 0, 255), int(t[3] or t.b, 0, 255)
    if not r or not g or not b then return nil end
    return { r, g, b }
end

local function paintSlot(t)
    if type(t) ~= 'table' then return nil end
    local slot = { type = int(t.type, 0, 5, 0) }
    slot.rgb = rgb(t.rgb)
    slot.index = int(t.index, 0, 255)
    if not slot.rgb and not slot.index then return nil end
    return slot
end

--- @return table build (always a valid build; bad fields are dropped)
function Schema.Sanitize(b)
    local out = Schema.Empty()
    if type(b) ~= 'table' then return out end

    if type(b.mods) == 'table' then
        for k, v in pairs(b.mods) do
            local mt = tonumber(k)
            if mt and Schema.MOD_PROPS[mt] then
                local idx = int(v, -1, MAX_INDEX)
                if idx then out.mods[tostring(mt)] = idx end
            end
        end
    end

    if type(b.toggles) == 'table' and b.toggles.turbo ~= nil then
        out.toggles.turbo = b.toggles.turbo == true
    end

    if type(b.paint) == 'table' then
        out.paint.primary = paintSlot(b.paint.primary)
        out.paint.secondary = paintSlot(b.paint.secondary)
        out.paint.pearl = int(b.paint.pearl, 0, 255)
        out.paint.wheel = int(b.paint.wheel, 0, 255)
        out.paint.interior = int(b.paint.interior, 0, 255)
        out.paint.dashboard = int(b.paint.dashboard, 0, 255)
    end

    if type(b.wheels) == 'table' then
        local wt = int(b.wheels.type, 0, 12)
        if wt then
            out.wheels = { type = wt, front = int(b.wheels.front, -1, MAX_INDEX, -1), rear = int(b.wheels.rear, -1, MAX_INDEX) }
        end
    end

    out.windowTint = int(b.windowTint, -1, 6)
    out.roofLivery = int(b.roofLivery, -1, 30)
    out.plateIndex = int(b.plateIndex, 0, 12)
    out.intake = int(b.intake, 0, 3)
    out.nitro = int(b.nitro, 0, 3)
    out.ecuUnlock = int(b.ecuUnlock, 0, 1)
    out.tyres = int(b.tyres, 0, 2)
    out.engineSound = int(b.engineSound, 0, #(Config.EngineSounds or {}))
    out.antilag = int(b.antilag, 0, 1)
    out.handling = int(b.handling, 0, 2)
    out.launch = int(b.launch, 0, 1)
    out.airsusp = int(b.airsusp, 0, 1)
    out.gearbox = int(b.gearbox, 0, 1)
    if b.plateText then
        local ok, t = Plates.Valid(b.plateText)
        out.plateText = ok and t or nil
    end
    out.wheelFit = Schema.TuneClean('wheelFit', b.wheelFit)
    out.stance = Schema.TuneClean('stance', b.stance)
    out.ecu = Schema.TuneClean('ecu', b.ecu)
    if type(b.extras) == 'table' then
        local e = {}
        for k, v in pairs(b.extras) do
            local id = int(k, 0, 12)
            if id and type(v) == 'boolean' then e[tostring(id)] = v end
        end
        if next(e) then out.extras = e end
    end

    if type(b.lights) == 'table' then
        local l, o = b.lights, {}
        if l.xenon ~= nil then o.xenon = l.xenon == true end
        o.xenonColor = int(l.xenonColor, -1, 12)
        if type(l.neon) == 'table' then o.neon = { l.neon[1] == true, l.neon[2] == true, l.neon[3] == true, l.neon[4] == true } end
        o.neonColor = rgb(l.neonColor)
        if l.smoke ~= nil then o.smoke = l.smoke == true end
        o.smokeColor = rgb(l.smokeColor)
        if next(o) then out.lights = o end
    end
    return out
end

--- Patch -> new build. A patch uses the build's own shape; keys it does not mention are kept.
function Schema.Apply(build, patch)
    local out = U.DeepCopy(Schema.Sanitize(build))
    if type(patch) ~= 'table' then return out end
    if type(patch.mods) == 'table' then
        for k, v in pairs(patch.mods) do out.mods[tostring(k)] = v end
    end
    if type(patch.toggles) == 'table' then
        for k, v in pairs(patch.toggles) do out.toggles[k] = v end
    end
    if type(patch.paint) == 'table' then
        for k, v in pairs(patch.paint) do out.paint[k] = v end
    end
    if patch.wheels ~= nil then out.wheels = patch.wheels end
    if patch.windowTint ~= nil then out.windowTint = patch.windowTint end
    if patch.roofLivery ~= nil then out.roofLivery = patch.roofLivery end
    if patch.plateIndex ~= nil then out.plateIndex = patch.plateIndex end
    if patch.intake ~= nil then out.intake = patch.intake end
    if patch.nitro ~= nil then out.nitro = patch.nitro end
    if patch.ecuUnlock ~= nil then out.ecuUnlock = patch.ecuUnlock end
    if patch.tyres ~= nil then out.tyres = patch.tyres end
    if patch.engineSound ~= nil then out.engineSound = patch.engineSound end
    if patch.antilag ~= nil then out.antilag = patch.antilag end
    if patch.handling ~= nil then out.handling = patch.handling end
    if patch.launch ~= nil then out.launch = patch.launch end
    if patch.airsusp ~= nil then out.airsusp = patch.airsusp end
    if patch.gearbox ~= nil then out.gearbox = patch.gearbox end
    if patch.plateText ~= nil then out.plateText = patch.plateText or nil end
    if patch.wheelFit ~= nil then out.wheelFit = patch.wheelFit end
    if patch.stance ~= nil then out.stance = patch.stance end
    if patch.ecu ~= nil then out.ecu = patch.ecu end
    if type(patch.extras) == 'table' then
        out.extras = out.extras or {}
        for k, v in pairs(patch.extras) do out.extras[tostring(k)] = v end
    end
    if type(patch.lights) == 'table' then
        out.lights = out.lights or {}
        for k, v in pairs(patch.lights) do out.lights[k] = v end
    end
    return Schema.Sanitize(out)
end

--- Build -> aty_lib vehicle props keys, for the framework's vehicle table.
function Schema.ToPropsPatch(build)
    build = Schema.Sanitize(build)
    local p = {}
    for k, v in pairs(build.mods) do
        local key = Schema.MOD_PROPS[tonumber(k)]
        if key then p[key] = v end
    end
    if build.toggles.turbo ~= nil then p.modTurbo = build.toggles.turbo end
    local pr, se = build.paint.primary, build.paint.secondary
    if pr then p.color1 = pr.rgb or pr.index end
    if se then p.color2 = se.rgb or se.index end
    if build.paint.pearl then p.pearlescentColor = build.paint.pearl end
    if build.paint.wheel then p.wheelColor = build.paint.wheel end
    if build.paint.interior then p.interiorColor = build.paint.interior end
    if build.paint.dashboard then p.dashboardColor = build.paint.dashboard end
    if build.wheels then
        p.wheels = build.wheels.type
        p.modFrontWheels = build.wheels.front
        if build.wheels.rear then p.modBackWheels = build.wheels.rear end
    end
    if build.windowTint then p.windowTint = build.windowTint end
    if build.roofLivery then p.liveryRoof = build.roofLivery end
    if build.plateIndex then p.plateIndex = build.plateIndex end
    if build.extras then p.extras = U.DeepCopy(build.extras) end
    local l = build.lights
    if l then
        if l.xenon ~= nil then p.modXenon = l.xenon end
        if l.xenonColor then p.xenonColor = l.xenonColor == -1 and 255 or l.xenonColor end
        if l.neon then p.neonEnabled = l.neon end
        if l.neonColor then p.neonColor = l.neonColor end
        if l.smoke ~= nil then p.modSmokeEnabled = l.smoke end
        if l.smokeColor then p.tyreSmokeColor = l.smokeColor end
    end
    -- Fields aty_lib's props do not carry live under one key of ours.
    if build.tyres then p.modCustomTiresF, p.modCustomTiresR = build.tyres == 1, build.tyres == 1 end
    p.atyMech = { v = Schema.VERSION, paintType1 = pr and pr.type or nil, paintType2 = se and se.type or nil, intake = build.intake, nitro = build.nitro,
        tyres = build.tyres, wheelFit = build.wheelFit, stance = build.stance, ecu = build.ecu, ecuUnlock = build.ecuUnlock,
        engineSound = build.engineSound, antilag = build.antilag, handling = build.handling, launch = build.launch, airsusp = build.airsusp, gearbox = build.gearbox }
    return p
end

--- Stored framework props -> build (server baseline when a vehicle has no build row yet).
function Schema.FromProps(props)
    local b = Schema.Empty()
    if type(props) ~= 'table' then return b end
    for mt, key in pairs(Schema.MOD_PROPS) do
        if props[key] ~= nil then b.mods[tostring(mt)] = props[key] end
    end
    if props.modTurbo ~= nil then b.toggles.turbo = props.modTurbo == true or props.modTurbo == 1 end
    local meta = type(props.atyMech) == 'table' and props.atyMech or {}
    local function slot(c, t)
        if type(c) == 'table' then return { type = t or 0, rgb = c } end
        if type(c) == 'number' then return { type = t or 0, index = c } end
        return nil
    end
    b.paint.primary = slot(props.color1, meta.paintType1)
    b.paint.secondary = slot(props.color2, meta.paintType2)
    b.paint.pearl = props.pearlescentColor
    b.paint.wheel, b.paint.interior, b.paint.dashboard = props.wheelColor, props.interiorColor, props.dashboardColor
    if props.wheels ~= nil then
        b.wheels = { type = props.wheels, front = props.modFrontWheels or -1, rear = props.modBackWheels }
    end
    b.windowTint = props.windowTint
    b.intake, b.nitro = meta.intake, meta.nitro
    b.wheelFit, b.stance, b.ecu, b.ecuUnlock = meta.wheelFit, meta.stance, meta.ecu, meta.ecuUnlock
    b.engineSound, b.antilag, b.handling = meta.engineSound, meta.antilag, meta.handling
    b.launch, b.airsusp, b.gearbox = meta.launch, meta.airsusp, meta.gearbox
    b.tyres = meta.tyres or ((props.modCustomTiresF == true or props.modCustomTiresF == 1) and 1 or nil)
    b.roofLivery = props.liveryRoof
    b.plateIndex = props.plateIndex
    if type(props.extras) == 'table' then
        b.extras = {}
        for k, v in pairs(props.extras) do b.extras[tostring(k)] = v == true or v == 1 end
    end
    local l = {}
    if props.modXenon ~= nil then l.xenon = props.modXenon == true or props.modXenon == 1 end
    if type(props.xenonColor) == 'number' then l.xenonColor = props.xenonColor == 255 and -1 or props.xenonColor end
    if type(props.neonEnabled) == 'table' then l.neon = { props.neonEnabled[1], props.neonEnabled[2], props.neonEnabled[3], props.neonEnabled[4] } end
    if type(props.neonColor) == 'table' then l.neonColor = props.neonColor end
    if props.modSmokeEnabled ~= nil then l.smoke = props.modSmokeEnabled == true or props.modSmokeEnabled == 1 end
    if type(props.tyreSmokeColor) == 'table' then l.smokeColor = props.tyreSmokeColor end
    b.lights = l
    return Schema.Sanitize(b)
end

local function deepEqual(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= 'table' then return a == b end
    for k, v in pairs(a) do
        if not deepEqual(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

--- Two builds equal on every field we own? (json key order is not stable, so compare the tables)
function Schema.Equal(a, b)
    -- a plate text is not a prop: compared on its own
    if (a and a.plateText) ~= (b and b.plateText) then return false end
    return deepEqual(Schema.ToPropsPatch(a), Schema.ToPropsPatch(b))
end

--- The props keys a build owns, compared against stored props: true when the stored copy drifted.
function Schema.PropsDiffer(build, props)
    if type(props) ~= 'table' then return true end
    for k, v in pairs(Schema.ToPropsPatch(build)) do
        if k ~= 'atyMech' and not deepEqual(v, props[k]) then return true end
    end
    return false
end
