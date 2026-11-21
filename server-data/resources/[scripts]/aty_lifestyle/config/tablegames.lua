--[[
    Table games: Last Card (a shedding card game) and LS Tycoon (a property board game).
    Both run fully on the server (server/lastcard.lua, server/tycoon.lua): the server owns the deck / board,
    shuffles, validates every move and decides the winner. Players sit around a game table station
    (config/stations.lua: cardtable / boardtable) and play on the table itself: every client near the table
    builds the same scene from the server state with local props (no NUI). Stakes come from the lobby.
]]

-- Table view (client): the seated player's camera over the table, the mouse cursor and the info block.
Config.TableView = {
    topZ = 0.81,                  -- table top above the station floor when the table prop can't be measured (prop_chateau_table_01: 0.81)
    cam = { back = 0.0, up = 1.05, lookAt = -0.1, fov = 55.0 },    -- just outside the table edge above your seat (your ped is hidden on your screen), aimed at the table
}

-- Models. aty_* names are custom streamed models (put the .ydr / .ytd files in stream/); while one is
-- missing the stock fallback is used and the face / value is written over it with 3D text.
--   Last Card: no models, the faces are images (see card below).
--   Tycoon:    aty_ty_die, aty_ty_token_1..6, aty_ty_house, aty_ty_hotel are streamed (stream/*.ydr + aty_tablegames.ytyp,
--              rebuilt with anims/tablegames_props.py in Blender + Sollumz); aty_ty_board is optional (else the image).
Config.TableModels = {
    -- Last Card faces are images (images/cards/<colour>_<value>.png + back.png, 256 x 384) loaded as a runtime
    -- texture dictionary and drawn on the table / your hand on screen; replace the PNGs to restyle the deck
    card = { txd = 'aty_lc_cards', path = 'images/cards/%s.png' },
    -- board: custom model, else the image images/board/board.png (+ die_1..6.png) drawn on the table
    board = { model = 'aty_ty_board', z = 0.0, txd = 'aty_ty_board', path = 'images/board/%s.png' },
    token = { model = 'aty_ty_token_%d', fallback = { 'vw_prop_chip_10dollar_x1', 'vw_prop_chip_50dollar_x1', 'vw_prop_chip_100dollar_x1',
        'vw_prop_chip_500dollar_x1', 'vw_prop_chip_1kdollar_x1', 'vw_prop_chip_5kdollar_x1' } },
    house = { model = 'aty_ty_house', fallback = 'vw_prop_chip_10dollar_st' },
    hotel = { model = 'aty_ty_hotel', fallback = 'vw_prop_chip_10kdollar_st' },
    die = { model = 'aty_ty_die', z = 0.0, size = 0.022 },   -- pivot on the bottom face; 1 on +Z, 2 +X, 3 +Y, 4 -Y, 5 -X, 6 -Z
}

-- Seats around a table station (shared by both games): chairs are spawned locally around the table prop,
-- the player sits on theirs with a seated card-game idle. Seat i sits at angle (i - 1) x 360 / seats.
Config.TableSeating = {
    seats = 6,
    perGame = { chess = 2, checkers = 2, batak = 4, pisti = 4 },   -- seats (and chairs) per game; the others use `seats`
    radius = 1.0,                 -- metres from the table centre to the chair (table edge 0.66; its legs sit between the seats, propYaw 45)
    chair = 'prop_chateau_chair_01', -- the bistro chair of prop_chateau_table_01 (nil = no chairs)
    chairHeading = 180.0,         -- added to the "face the table" heading for the chair model's front
    sitZ = 0.5,                   -- seat height above the station floor (prop_chateau_chair_01 seat 0.43 + the scenario's offset)
    sitBack = 0.0,                -- extra metres away from the table for the seated ped
    botRootZ = 0.5,               -- bots: ped root above the floor while seated (chair-sit clip played in place)
    botBack = 0.05,               -- bots: extra metres back from the table (onto the chair seat)
    leaveDistance = 4.0,          -- the server drops a player who walks this far from the table
    -- seat scenario: network-synced, so every client sees the player on the chair
    scenario = 'PROP_HUMAN_SEAT_CHAIR_MP_PLAYER',
}

-- Bots (NPC seats) for both table games: the lobby's NPC buttons fill empty seats (also in a lobby with other
-- players). Bots play on the server after a short think; games with bots take no stakes, count no wins and give
-- gains x gainScale. easy = random legal moves, forgets calls; smart = sensible play, calls and catches.
Config.TableBots = {
    enabled = true,
    counts = { 1, 3, 5 },                     -- the lobby offers these bot counts per level (capped by free seats)
    levels = {
        { id = 'easy', label = 'tg_bot_easy' },
        { id = 'smart', label = 'tg_bot_smart' },
    },
    -- per game: other levels / counts (two-player board games get one bot with three strengths)
    games = {
        chess = { counts = { 1 }, levels = { { id = 'easy', label = 'tg_bot_easy', sub = 'tg_bot_1' }, { id = 'normal', label = 'tg_bot_normal', sub = 'tg_bot_1' }, { id = 'hard', label = 'tg_bot_hard', sub = 'tg_bot_1' } } },
        checkers = { counts = { 1 }, levels = { { id = 'easy', label = 'tg_bot_easy', sub = 'tg_bot_1' }, { id = 'normal', label = 'tg_bot_normal', sub = 'tg_bot_1' }, { id = 'hard', label = 'tg_bot_hard', sub = 'tg_bot_1' } } },
        batak = { counts = { 1, 2, 3 } },
        pisti = { counts = { 1, 3 } },
        blackjack = { counts = { 1, 2, 3, 4 } },
    },
    think = { 900, 1900 },                    -- ms before a bot acts
    react = { 1200, 2600 },                   -- ms before a smart bot catches a missed "last card" call
    gainScale = 0.5,
    names = { 'Dana', 'Marco', 'Yusuf', 'Kate', 'Leo', 'Mira', 'Omar', 'Nina', 'Theo', 'Selin' },
    models = { 'a_m_y_business_02', 'a_f_y_business_01', 'a_m_m_bevhills_01', 'a_f_y_hipster_02', 'a_m_y_vinewood_01', 'a_f_y_vinewood_02' },
}

-- Chess / checkers on the table (client): board image + streamed pieces (stream/aty_ch_*, aty_ck_*).
Config.TableBoardView = {
    txd = 'aty_tg_boards', path = 'images/board/%s.png',
    frame = 64 / 1024,                         -- frame share of the board image per side
    cam = { back = -0.43, up = 0.62, lookAt = 0.04, fov = 50.0 },   -- closer than Config.TableView.cam: over your edge of the board
    chess = { square = 0.05, model = 'aty_ch_%s', stack = 0.0, knightYaw = 90.0 },   -- knightYaw turns the knights if they face sideways
    checkers = { square = 0.05, model = 'aty_ck_%s', stack = 0.0072, crown = 'aty_ck_crown' },   -- a king = a man + the gold crown on top
}

-- Batak / Pişti / Blackjack on the table (client): images/cards52/<S|H|D|C>_<2..14>.png + back.png.
Config.TableCardView = {
    txd = 'aty_cards52', path = 'images/cards52/%s.png',
    card = { w = 0.064, h = 0.096 },           -- cards on the table (metres)
    screen = { y = 0.86, h = 0.22, overlap = 0.5, maxWidth = 0.66, tilt = 2.0, lift = 0.05 },   -- your hand on screen
    others = { dist = 0.30, spread = 0.016 },  -- face-down hands at the other seats
    trickDist = 0.09,                          -- Batak: a played card lies this far towards its player
    deck = { -0.16, 0.0 },                     -- Pişti: the deck beside the pile
    batakMinBid = 5,
    bjDealerY = 0.0, bjSpread = 0.05,          -- Blackjack: dealer card spacing
    bjDealerDist = 0.16,                       -- dealer cards this far from the centre towards the dealer's seat
    bjHandDist = 0.27, bjHandGap = 0.11,       -- Blackjack: player hands in front of their seat (split hands side by side)
    bjCircleDist = 0.16, bjCircleR = 0.04,     -- betting circle (the bet's chips stand in it)
    bjBankDist = 0.36, bjBankSide = 0.09, bjMaxStacks = 5,   -- the player's own chip stacks beside their cards
    bjChips = { 'vw_prop_chip_10dollar_st', 'vw_prop_chip_50dollar_st', 'vw_prop_chip_100dollar_st', 'vw_prop_chip_500dollar_st' },
    bjShoe = { 0.24, 0.2 },                    -- card shoe: distance towards the dealer, sideways offset
    bjShoeModel = 'aty_bj_shoe',
    bjDealMs = 380,                            -- a dealt card slides out of the shoe this long
    bjFelt = { path = 'images/board/bj_felt.png', w = 1.0, h = 0.625 },   -- green felt under the game (1024 x 640 image)
}

Config.Games.lastcard = {
    modes = {
        { id = 'classic', label = 'mode_lc_classic', min = 2, max = 6 },
    },
    handSize = 7,
    turnSeconds = 30,             -- an idle turn draws a card and passes automatically
    afkStrikes = 3,               -- idle turns in a row before the player is dropped
    lastCardPenalty = 2,          -- cards drawn when an opponent catches you on one card without the call
    timeLimit = 15 * 60,          -- quick end: after this many seconds the lowest hand score wins
    points = { number = 0, action = 20, wild = 50 },   -- hand score: number cards count their face value
    wildFourOnlyIfNoColor = true, -- Wild +4 only when you have no card of the current colour
    gains = { winner = { mind = 0.3 }, loser = { mind = 0.12 } },
    -- table layout (metres on the table top)
    view = {
        card = { w = 0.07, h = 0.105 },          -- cards on the table (metres)
        deck = { -0.07, 0.0 }, discard = { 0.07, 0.0 },
        screen = { y = 0.86, h = 0.24, overlap = 0.62, maxWidth = 0.62, tilt = 2.5, lift = 0.05 },   -- your hand on screen (fractions)
        others = { dist = 0.30, spread = 0.018, max = 14 },                       -- face-down fans at the other seats
        colors = { r = { 229, 72, 77 }, y = { 242, 194, 48 }, g = { 47, 179, 95 }, b = { 59, 123, 220 }, w = { 30, 30, 36 } },
    },
}

-- LS Tycoon board: 40 squares in a loop, Start at 0, Jail at 10, rest stop at 20, Go to Jail at 30.
-- kind = start | street | transit | utility | tax | fortune | community | jail | rest | gotojail
-- street: group (colour set), price, rent = { base, 1 house, 2, 3, 4, hotel }, house = build cost per level.
local function street(name, group, price, house, rent) return { kind = 'street', name = name, group = group, price = price, house = house, rent = rent } end
local function transit(name) return { kind = 'transit', name = name, price = 200 } end
local function utility(name) return { kind = 'utility', name = name, price = 150 } end

Config.Games.tycoon = {
    modes = {
        { id = 'quick', label = 'mode_ty_quick', min = 2, max = 6 },
        { id = 'classic', label = 'mode_ty_classic', min = 2, max = 6 },
    },
    startCash = 1500,
    payday = 200,                 -- collected when passing / landing on Start
    jailFine = 50,
    jailTries = 3,                -- failed doubles before the fine is forced
    turnSeconds = 45,             -- an idle turn rolls / declines / ends automatically
    afkStrikes = 3,
    mortgageRate = 0.5,           -- mortgage value = price x this
    unmortgageRate = 1.1,         -- lifting a mortgage costs mortgage value x this
    houseSellRate = 0.5,          -- houses sell back to the bank at half the build cost
    -- quick game: ends after `rounds` full rounds or `minutes`, whichever comes first; the richest player
    -- (cash + property value + building value) wins. Classic: last player standing (hard cap below).
    quick = { rounds = 20, minutes = 25 },
    classic = { rounds = 200, minutes = 120 },
    transitRent = { 25, 50, 100, 200 },
    utilityFactor = { 4, 10 },    -- dice x 4 with one utility, x 10 with both
    groups = {
        brown = '#8d5a3b', sky = '#7fd3f7', pink = '#e36bb0', orange = '#f39a3d',
        red = '#e5484d', yellow = '#f2d13d', green = '#3dbb6b', navy = '#3e5bd9',
    },
    board = {
        { kind = 'start', name = 'ty_sq_start' },
        street('Davis Ave', 'brown', 60, 50, { 2, 10, 30, 90, 160, 250 }),
        { kind = 'community', name = 'ty_sq_community' },
        street('Grove Street', 'brown', 60, 50, { 4, 20, 60, 180, 320, 450 }),
        { kind = 'tax', name = 'ty_sq_city_tax', amount = 200 },
        transit('LSIA Terminal'),
        street('Strawberry Ave', 'sky', 100, 50, { 6, 30, 90, 270, 400, 550 }),
        { kind = 'fortune', name = 'ty_sq_fortune' },
        street('Forum Drive', 'sky', 100, 50, { 6, 30, 90, 270, 400, 550 }),
        street('Mirror Park', 'sky', 120, 50, { 8, 40, 100, 300, 450, 600 }),
        { kind = 'jail', name = 'ty_sq_jail' },
        street('La Mesa', 'pink', 140, 100, { 10, 50, 150, 450, 625, 750 }),
        utility('LS Water & Power'),
        street('Little Seoul', 'pink', 140, 100, { 10, 50, 150, 450, 625, 750 }),
        street('Textile City', 'pink', 160, 100, { 12, 60, 180, 500, 700, 900 }),
        transit('Union Depot'),
        street('Vespucci Canals', 'orange', 180, 100, { 14, 70, 200, 550, 750, 950 }),
        { kind = 'community', name = 'ty_sq_community' },
        street('Del Perro Pier', 'orange', 180, 100, { 14, 70, 200, 550, 750, 950 }),
        street('Pillbox Hill', 'orange', 200, 100, { 16, 80, 220, 600, 800, 1000 }),
        { kind = 'rest', name = 'ty_sq_rest' },
        street('Hawick Ave', 'red', 220, 150, { 18, 90, 250, 700, 875, 1050 }),
        { kind = 'fortune', name = 'ty_sq_fortune' },
        street('Alta Street', 'red', 220, 150, { 18, 90, 250, 700, 875, 1050 }),
        street('Burton', 'red', 240, 150, { 20, 100, 300, 750, 925, 1100 }),
        transit('Metro Line'),
        street('Rockford Hills', 'yellow', 260, 150, { 22, 110, 330, 800, 975, 1150 }),
        street('Morningwood', 'yellow', 260, 150, { 22, 110, 330, 800, 975, 1150 }),
        utility('LS Gas Co.'),
        street('Richman', 'yellow', 280, 150, { 24, 120, 360, 850, 1025, 1200 }),
        { kind = 'gotojail', name = 'ty_sq_gotojail' },
        street('Vinewood Hills', 'green', 300, 200, { 26, 130, 390, 900, 1100, 1275 }),
        street('Vinewood Blvd', 'green', 300, 200, { 26, 130, 390, 900, 1100, 1275 }),
        { kind = 'community', name = 'ty_sq_community' },
        street('Galileo Park', 'green', 320, 200, { 28, 150, 450, 1000, 1200, 1400 }),
        transit('Sandy Shores Bus'),
        { kind = 'fortune', name = 'ty_sq_fortune' },
        street('Chumash', 'navy', 350, 200, { 35, 175, 500, 1100, 1300, 1500 }),
        { kind = 'tax', name = 'ty_sq_luxury_tax', amount = 100 },
        street('Pacific Bluffs', 'navy', 400, 200, { 50, 200, 600, 1400, 1700, 2000 }),
    },
    -- card decks: text = locale key ty_card_<id>; do = effect
    --   money n (+ gets, - pays) | to square (collect payday when passing) | back n | jail | free (get out of jail)
    --   each n (+ every other player pays you, - you pay each) | repairs { house, hotel } | nearest transit|utility
    fortune = {
        { id = 'f_start', to = 0 },
        { id = 'f_bluffs', to = 39 },
        { id = 'f_hawick', to = 21 },
        { id = 'f_lsia', to = 5 },
        { id = 'f_transit', nearest = 'transit' },
        { id = 'f_utility', nearest = 'utility' },
        { id = 'f_dividend', money = 50 },
        { id = 'f_free', free = true },
        { id = 'f_back3', back = 3 },
        { id = 'f_jail', jail = true },
        { id = 'f_repairs', repairs = { 25, 100 } },
        { id = 'f_speeding', money = -15 },
        { id = 'f_chair', each = -50 },
        { id = 'f_loan', money = 150 },
    },
    community = {
        { id = 'c_start', to = 0 },
        { id = 'c_bank_error', money = 200 },
        { id = 'c_doctor', money = -50 },
        { id = 'c_stock', money = 50 },
        { id = 'c_free', free = true },
        { id = 'c_jail', jail = true },
        { id = 'c_holiday', money = 100 },
        { id = 'c_refund', money = 20 },
        { id = 'c_birthday', each = 10 },
        { id = 'c_insurance', money = 100 },
        { id = 'c_hospital', money = -100 },
        { id = 'c_school', money = -50 },
        { id = 'c_consult', money = 25 },
        { id = 'c_street', repairs = { 40, 115 } },
        { id = 'c_contest', money = 10 },
        { id = 'c_inherit', money = 100 },
    },
    gains = { winner = { mind = 0.4 }, loser = { mind = 0.15 } },
    view = {
        size = 0.78,              -- board edge on the table (11 x 11 cells)
        -- nearly straight down over the whole board, your side at the bottom: every square readable and the
        -- tokens on their squares (a low seat view leaned the 3 cm tokens off them)
        cam = { from = 0.16, up = 1.0, lookAt = -0.02, fov = 48.0 },
        tokenSize = 0.021,        -- spacing of up to 6 tokens in a cell (3 x 2 grid)
        boardDiv = 10,            -- board image drawn as 10 x 10 cells (keeps it straight at any angle)
        hopMs = 170, slideMs = 550, hopHeight = 0.018,   -- token walk: one hop per square (jail / card jumps slide)
        throwSpeed = 1.1,         -- dice throw speed (m/s) towards the board centre
        dieSize = 0.04,
        dice = { { -0.035, -0.09 }, { 0.035, -0.09 } },
        tokenColors = { { 255, 210, 63 }, { 229, 72, 77 }, { 59, 123, 220 }, { 47, 179, 95 }, { 230, 230, 230 }, { 186, 104, 200 } },
    },
}
