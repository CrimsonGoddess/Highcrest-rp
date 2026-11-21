--[[
    Table games: Blackjack (server/blackjack.lua). The dealer is the house, 1-5 players play against the dealer.
    Chips: every player starts with `chips = stake` when the lobby stake is above 0, else `practiceChips`
    (play money, no cash-out). At the end of a staked match every human gets their chips back as money; profit
    above the stake pays Config.Wagers.houseCut to the venue and a loss goes to the venue as well.
]]
Config.Games.blackjack = {
    modes = {
        { id = 'quick', label = 'mode_bj_quick', min = 1, max = 5, rounds = 5 },
        { id = 'long', label = 'mode_bj_long', min = 1, max = 5, rounds = 10 },
    },
    decks = 6,                    -- cards in the shoe = 52 x decks
    reshufflePct = 0.25,          -- the shoe is reshuffled (discards back in) at the start of a round below this share
    practiceChips = 1000,         -- starting chips when the match has no stake (play money)
    -- bet limits scale with the starting chips: min = start x minBetPct (at least 1), max = start x maxBetPct
    minBetPct = 0.01,
    maxBetPct = 0.5,
    betSeconds = 20,              -- bet phase length; humans who did not bet get the minimum bet
    turnSeconds = 25,             -- an idle turn auto-stands the active hand
    afkStrikes = 3,               -- idle turns in a row before the player is dropped (their chips are still cashed out)
    roundPause = 6,               -- seconds the result stays on the table before the next round
    dealerRevealMs = 800,         -- pause after the hole card is turned
    dealerStepMs = 900,           -- pause between dealer draws
    naturalPays = 1.5,            -- natural blackjack pays 3:2 (bet x 1.5, rounded down); not after a split
    maxHands = 4,                 -- a player can split up to this many hands
    splitByValue = false,         -- false: only the same rank splits (K-K, not K-Q); true: any two 10-value cards
    doubleAfterSplit = true,
    botBet = { 1, 3 },            -- bots bet minBet x random(1..3)
    gains = { winner = { mind = 0.3 }, loser = { mind = 0.12 } },
    -- the dealer sits on this seat (a local casino-dealer ped on every client); players get the other seats,
    -- spread facing the dealer (n players -> seatsFor[n])
    dealerSeat = 4,
    dealerModels = { 's_f_y_casino_01', 's_m_y_casino_01' },
    seatsFor = { { 1 }, { 6, 2 }, { 6, 1, 2 }, { 5, 6, 2, 3 }, { 5, 6, 1, 2, 3 } },
}
