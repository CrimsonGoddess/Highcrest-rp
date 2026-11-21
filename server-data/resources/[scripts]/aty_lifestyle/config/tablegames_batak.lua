--[[
    Batak (table game, server/batak.lua): four players, 13 cards each, bidding for the trump, solo scoring.
    The lobby's bots fill the empty seats (exactly four play).
]]
Config.Games.batak = {
    modes = {
        { id = 'quick', label = 'mode_bt_quick', min = 4, max = 4, hands = 4 },      -- 4 hands
        { id = 'classic', label = 'mode_bt_classic', min = 4, max = 4, hands = 8 },  -- 8 hands
    },
    minBid = 5,                   -- lowest bid; when everybody passes the dealer must take this
    maxBid = 13,                  -- all tricks
    turnSeconds = 30,             -- an idle turn passes / picks the best trump / plays the lowest legal card
    afkStrikes = 3,               -- idle turns in a row before the player is replaced by a bot (and leaves)
    scoredSeconds = 7,            -- pause showing the hand result before the next deal
    gains = { winner = { mind = 0.4 }, loser = { mind = 0.15 } },
}
