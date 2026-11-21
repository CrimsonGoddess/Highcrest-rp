Config = {}

Config.DrawText = 1 -- How DrawText3D renders prompts: 1 = 3D world text, 2 = GTA help notification, 3 = floating help text. Try 3 if prompts are hard to see or sit behind other UI.

-- Notifications. Every aty_* script shows its messages through aty_lib, so they all look
-- the same: dark card, coloured icon tile, title and text, a thin line counting down.
Config.Notify = {
    -- 'aty'  = aty_lib's own notifications (default).
    -- 'auto' = hand them to the notification resource your server already runs
    --          (okokNotify, infinity-notify, ox_lib, t-notify, then qb-core / es_extended).
    Provider = 'aty',
    Position = 'top-right', -- top-right, top-left, top-center, bottom-right, bottom-left, bottom-center, center-right, center-left
    Duration = 5000, -- ms a notification stays when the script does not say how long
    MaxVisible = 5, -- per position; the oldest one makes room for a new one
    Accent = '#16f7ef', -- colour of 'accent' notifications (announcements, achievements)
    HideInPauseMenu = true, -- fade out while the pause menu is open; the countdown waits
    Sound = true, -- a short frontend sound per notification (at most one per 150 ms)
    Sounds = {
        success = { 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
        error = { 'ERROR', 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
        warning = { 'NAV_LEFT_RIGHT', 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
        info = { 'NAV_UP_DOWN', 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
        accent = { 'NAV_UP_DOWN', 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    },
}

-- Turn this on when something registered through aty_lib does not appear. It traces every
-- call the library makes - CreatePedOnCoord, CreateBlipOnCoords, AddEntityZone, AddCircleZone,
-- RemoveZone and so on - in the order they happen, which is what tells you whether a world
-- is being built more than once or a zone is being removed right after it is added.
-- Failures always print regardless of this setting; this only adds the successful calls.
Config.Debug = false
Config.OldESX = false -- Set to true if you are using an old version of ESX (1.2 or earlier)
Config.LicenseType = "license" -- Options: "license", "xbl", "discord", "steam", "live", "fivem"
Config.PhotoType = "steam" -- Options: "steam", "discord", "none"
Config.NoImage = "https://avatar.iran.liara.run/public/1"
-- ms to wait for the database. A query that fails is reported as soon as the driver says so;
-- this budget is only for a driver that goes completely quiet, after which ExecuteSql returns
-- nil. Raise it for a slow or remote database. Note the difference in what you get back: a
-- query that succeeded with nothing to return gives {}, only "no answer at all" gives nil.
Config.SqlTimeout = 10000
Config.CallbackTimeout = 15000 -- ms. How long a client waits for a server callback before giving up.
Config.ScreenshotTimeout = 30000 -- ms. If the screenshot upload gives no answer in this time, TakeScreenshot returns nil instead of blocking the caller forever.

-- ms a fetched player object is reused before it is fetched again. Fetching it is the most
-- expensive thing scripts ask this library for, and they ask for it several times per action.
-- Money, items, job, group, metadata, login, logout and disconnect clear it immediately on
-- es_extended and qb-core, so this only bounds how long a field that changes without any of
-- those (ESX metadata, loadout, name) can lag. 0 turns the cache off.
Config.PlayerCacheTTL = 2000

-- Restarting aty_lib stops every resource that depends on it, and FiveM does not bring
-- any of them back - the server is left without those scripts, with nothing in the
-- console naming them. With this on they are started again automatically.
--
-- On by default: there is no state to protect. By the time this runs the dependents are
-- already stopped, so starting them can only put back what the restart took away.
Config.AutoRestartDependents = true