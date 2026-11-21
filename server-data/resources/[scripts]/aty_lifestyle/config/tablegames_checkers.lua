-- Checkers / English draughts (server/checkers.lua): two players, the bot (lobby NPC button) takes the free seat.
-- The first player in the lobby order plays red (ranks 1-3, moving up), the second black.
Config.Games.checkers = {
    modes = {
        { id = 'classic', label = 'mode_ck_classic', min = 2, max = 2 },
    },
    turnSeconds = 90,             -- an idle turn plays an automatic move
    afkStrikes = 2,               -- idle turns in a row before the player is dropped (forfeits)
    logSize = 10,                 -- log entries kept in the view
    drawMoves = 40,               -- moves EACH player may make without a capture or a crowning before the game is drawn
    drawCooldown = 2,             -- plies that must pass before the same player may offer a draw again
    drawAcceptBehind = 120,       -- bots accept a draw offer when they are behind by at least this much (man = 100, king = 160)
    gains = { winner = { mind = 0.3 }, loser = { mind = 0.12 } },
    -- evaluation (centipawns): man, king, advancement bonus per rank a man has moved, back-row guard bonus
    eval = { man = 100, king = 160, advance = 3, guard = 4 },
    -- Bot search: depth in plies (one ply = one complete move incl. its jump chain); easy plays a random legal move.
    -- yieldNodes = Wait(0) every N nodes so a long search never blocks the server.
    bots = {
        easy = { random = true },
        normal = { depth = 3 },
        hard = { depth = 5 },
    },
    yieldNodes = 400,
    maxExtend = 4,                -- extra plies the search may add at the horizon while a capture is pending
}
