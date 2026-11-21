--[[
    Pisti (table game, server/pisti.lua): the Turkish capture game. A 52 card deck, 4 cards to the table, 4 to
    every player at a time. Play a card: same rank as the top card or any jack takes the whole pile.
    Modes: duel (2 players) and four (4 players, everybody for themselves); the lobby's bots fill empty seats.
]]
Config.Games.pisti = {
    modes = {
        { id = 'duel', label = 'mode_ps_duel', min = 2, max = 2 },
        { id = 'four', label = 'mode_ps_four', min = 4, max = 4 },
    },
    -- 0 = a single deck decides the game; > 0 = keep dealing new decks until somebody has at least this
    -- many points at the end of a deck (the highest total wins; a tie at the top plays another deck)
    target = 0,
    turnSeconds = 25,             -- an idle turn plays a random card
    afkStrikes = 3,               -- idle turns in a row before the player is replaced by a bot (and leaves)
    scoredSeconds = 7,            -- pause showing the deck result before the next deck
    -- points at the end of a deck (with the default values the cards of one deck are worth 3 + 2 + 3 + 4 + 4 = 16)
    points = {
        mostCards = 3,            -- most captured cards (a tie: nobody)
        twoClubs = 2,
        tenDiamonds = 3,
        ace = 1,
        jack = 1,
        pisti = 10,               -- capturing a lone card with the same rank
        jackPisti = 20,           -- a jack on a lone jack
    },
    gains = { winner = { mind = 0.35 }, loser = { mind = 0.12 } },
}
