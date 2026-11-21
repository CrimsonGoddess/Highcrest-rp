-- Chess (server/chess.lua): two players, the bot (lobby NPC button) takes the free seat. Everything is decided
-- on the server; the first player in the lobby order plays white.
Config.Games.chess = {
    modes = {
        { id = 'classic', label = 'mode_ch_classic', min = 2, max = 2 },
    },
    turnSeconds = 120,            -- an idle turn plays an automatic move
    afkStrikes = 2,               -- idle turns in a row before the player is dropped (loses on time)
    logSize = 10,                 -- log entries kept in the view
    drawCooldown = 2,             -- plies that must pass before the same player may offer a draw again
    drawAcceptBehind = 150,       -- bots accept a draw offer when they are behind by at least this much material (centipawns)
    maxHalfMoves = 100,           -- 50-move rule: the game is drawn after this many half-moves without a pawn move or capture
    gains = { winner = { mind = 0.35 }, loser = { mind = 0.15 } },
    -- Bot search (server/chess.lua): depth in plies, noise = random centipawns added to every root move
    -- (0 = always the best), quiesce = keep searching captures at the horizon, yieldNodes = Wait(0) every N nodes
    -- so a long search never blocks the server.
    bots = {
        easy = { depth = 1, noise = 170, quiesce = false },
        normal = { depth = 2, noise = 25, quiesce = true },
        hard = { depth = 3, noise = 0, quiesce = true },
    },
    yieldNodes = 400,
    qdepth = 6,                   -- max capture-only plies below the horizon
}
