--[[
    Busking: a 4-lane rhythm game; every note you hit is heard by nearby players (synthesised in their
    browser, so there are no audio files). Songs are public-domain melodies written as
    "NOTE[:beats]" tokens (C4 = middle C, # for sharps, R for a rest; default 1 beat).
]]
Config.Busking = {
    item = 'guitar',             -- using it starts busking where you stand (nil = stations only)
    hearRadius = 35.0,
    minSpacing = 22.0,           -- metres from another busker
    noBuskZones = {},            -- { { coords = vector3(...), radius = 50.0 }, ... }
    hitMs = 170, perfectMs = 70, -- note judgement windows
    leadMs = 2200,               -- first note after the start
    tip = { min = 5, max = 2500, cooldown = 10 },
    npc = {
        enabled = true,
        everySeconds = 30,
        min = 4, max = 14,       -- per tick at 100 % accuracy and Music 0
        musicBonus = 1.0,        -- Music 100 -> x2
        minAccuracy = 0.55,
        perHour = 250,           -- cap per character per hour
    },
    skillGain = 0.6,             -- Music points per song at 100 % accuracy
    mindGain = 0.15,
    anim = { 'amb@world_human_musician@guitar@male@base', 'base' },
    prop = { model = 'prop_acc_guitar_01', bone = 24818, pos = { -0.1, 0.31, 0.1 }, rot = { 0.0, 20.0, 150.0 } },
    caseModel = 'sf_prop_sf_guitar_case_01a',
    caseOffset = { 0.0, 0.85, 0.0 },
    songs = {
        {
            id = 'ode', title = 'Ode to Joy', bpm = 104,
            notes = 'E4 E4 F4 G4 G4 F4 E4 D4 C4 C4 D4 E4 E4:1.5 D4:0.5 D4:2 '
                .. 'E4 E4 F4 G4 G4 F4 E4 D4 C4 C4 D4 E4 D4:1.5 C4:0.5 C4:2',
        },
        {
            id = 'twinkle', title = 'Twinkle Twinkle Little Star', bpm = 100,
            notes = 'C4 C4 G4 G4 A4 A4 G4:2 F4 F4 E4 E4 D4 D4 C4:2 '
                .. 'G4 G4 F4 F4 E4 E4 D4:2 G4 G4 F4 F4 E4 E4 D4:2 '
                .. 'C4 C4 G4 G4 A4 A4 G4:2 F4 F4 E4 E4 D4 D4 C4:2',
        },
        {
            id = 'grace', title = 'Amazing Grace', bpm = 92,
            notes = 'D4 G4:2 B4:0.5 G4:0.5 B4:2 A4 G4:2 E4 D4:2 '
                .. 'D4 G4:2 B4:0.5 G4:0.5 B4:2 A4 D5:3 '
                .. 'B4 D5:1.5 B4:0.5 D5:0.5 B4:0.5 G4:2 D4 E4:1.5 G4:0.5 G4:0.5 E4:0.5 D4:2 '
                .. 'D4 G4:2 B4:0.5 G4:0.5 B4:2 A4 G4:3',
        },
        {
            id = 'greensleeves', title = 'Greensleeves', bpm = 112,
            notes = 'A4 C5:2 D5 E5:1.5 F5:0.5 E5 D5:2 B4 G4:1.5 A4:0.5 B4 C5:2 A4 '
                .. 'A4:1.5 G#4:0.5 A4 B4:2 G#4 E4:2 A4 C5:2 D5 E5:1.5 F5:0.5 E5 D5:2 B4 '
                .. 'G4:1.5 A4:0.5 B4 C5:1.5 B4:0.5 A4 G#4:1.5 F#4:0.5 G#4 A4:3',
        },
        {
            id = 'elise', title = 'Für Elise', bpm = 88,
            notes = 'E5:0.5 D#5:0.5 E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5 A4:1.5 '
                .. 'C4:0.5 E4:0.5 A4:0.5 B4:1.5 E4:0.5 G#4:0.5 B4:0.5 C5:1.5 '
                .. 'E4:0.5 E5:0.5 D#5:0.5 E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5 A4:1.5 '
                .. 'C4:0.5 E4:0.5 A4:0.5 B4:1.5 E4:0.5 C5:0.5 B4:0.5 A4:2',
        },
        {
            id = 'risingsun', title = 'House of the Rising Sun', bpm = 140,
            notes = 'A3 C4 E4 A4 E4 C4 C4 E4 G4 C5 G4 E4 D4 F#4 A4 D5 A4 F#4 F3 A3 C4 F4 C4 A3 '
                .. 'A3 C4 E4 A4 E4 C4 C4 E4 G4 C5 G4 E4 E3 G#3 B3 E4 B3 G#3 E3 G#3 B3 E4:3',
        },
        {
            id = 'canon', title = 'Canon in D', bpm = 120,
            notes = 'D4 F#4 A4 D5 A3 C#4 E4 A4 B3 D4 F#4 B4 F#3 A3 C#4 F#4 '
                .. 'G3 B3 D4 G4 D4 F#4 A4 D5 G3 B3 D4 G4 A3 C#4 E4 A4 '
                .. 'D5 A4 F#4 D4 A4 E4 C#4 A3 B4 F#4 D4 B3 F#4 C#4 A3 F#3 '
                .. 'G4 D4 B3 G3 D5 A4 F#4 D4 G4 D4 B3 G3 A4 E4 C#4 A3:2',
        },
    },
}

--[[
    Painting: a real canvas in the NUI. Artworks are stored as WebP data URLs (size-capped) and handed out
    as `painting` items whose metadata points at the artwork row.
]]
Config.Painting = {
    width = 480, height = 360,
    maxBytes = 220000,           -- data URL characters (~160 KB image)
    thumbMaxBytes = 16000,
    titleMax = 40,
    minSeconds = 30,             -- a painting session shorter than this is refused
    perDay = 5,                  -- paintings per character per day
    canvasItem = 'canvas',       -- consumed when the painting is saved (nil = free)
    paintingItem = 'painting',
    sketchbookItem = 'sketchbook', -- paint anywhere with this item (nil = easels only)
    palette = {
        '#000000', '#3b3b3b', '#7a7a7a', '#c4c4c4', '#ffffff', '#5c3a21',
        '#9b5b2f', '#d9a066', '#f5d6a8', '#7a1f1f', '#d32f2f', '#ff7a7a',
        '#e65100', '#ffb74d', '#ffe066', '#827717', '#43a047', '#a5d6a7',
        '#00695c', '#26c6da', '#1e3a8a', '#2f6fdf', '#7e57c2', '#e91e63',
    },
    brushes = { 2, 4, 8, 14, 24, 40 },
    previewEverySeconds = 20,    -- live preview for watchers
    gallery = {
        base = 60,               -- price for an artist with Art 0
        perSkill = 4,            -- + artist's Art x this
        max = 520,
        perDay = 3,              -- sales per seller per day
    },
    skillGain = 1.0,             -- Art points per finished painting
    saleSkillGain = 0.5,
    anim = { 'amb@world_human_clipboard@male@base', 'base' },
    props = {
        { model = 'p_amb_clipboard_01', bone = 36029, pos = { 0.16, 0.08, 0.1 }, rot = { -130.0, -50.0, 0.0 } },
        { model = 'prop_pencil_01', bone = 58866, pos = { 0.11, -0.02, 0.001 }, rot = { -120.0, 0.0, 0.0 } },
    },
    reportWebhookAt = 1,         -- send a webhook on the Nth report of an artwork
}
