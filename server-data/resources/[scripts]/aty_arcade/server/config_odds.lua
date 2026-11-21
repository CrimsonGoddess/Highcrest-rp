-- Server-only odds (spec section 4.8). This file is loaded as a server script only, so the win
-- chances, payout counter and rarity tables never reach clients (shared/config*.lua is sent to
-- every player). Tune them here, not in the shared files.
ServerConfig = ServerConfig or {}

ServerConfig.Odds = {
    Claw = {
        -- Power model (reference A.2: pickup power / retain power are separate + payout counter)
        Power = {
            -- server RNG picks from the range. A weak round never keeps the plush (Claw.Decide), so its pickup only says how
            -- often a well-aimed weak drop lifts the plush and lets it slip (slip_rise / slip_transit) instead of closing empty
            -- (miss_close); 0.85+ makes a good aim visibly grab, a poor aim (low alignment) still mostly closes on nothing.
            weak   = { pickup = { 0.85, 1.00 }, retain = { 0.15, 0.45 } },
            strong = { pickup = { 0.90, 1.00 }, retain = { 0.85, 1.00 } },
        },

        -- Payout counter. Config.Claw.Payout (shared) keeps Mode and TargetPct.
        Payout = {
            Every       = 15,       -- integer: one strong round every N plays in 'fixed' mode (Vice example: 10$ prize / 1$ try -> 15)
            Jitter      = 3,        -- integer: +-random deviation (so it cannot be predicted)
            BaseStrongChance = 0.02,-- number: strong-round chance independent of the counter
        },

        Alignment = {
            Full     = 0.035,       -- m: below this horizontal distance (claw axis <-> plush center) alignment is 1.0
            Zero     = 0.11,        -- m: above this it is 0 (miss)
            Exponent = 1.5,
        },

        -- RiseF = the claw opening point on the way up (Config.Claw.Curve: f 0.60 = 1 cm off the floor, 0.70 = 11 cm, 0.78 = 22 cm,
        -- 0.95 = 43 cm). Below ~0.75 the plush barely leaves the pile and a weak round looked like no grab at all (2026-10-30 play
        -- test, plushes lying on their side: "I can never grab one" at f 0.64-0.73).
        Slip = { RiseWeight = 0.6, TransitWeight = 0.4, RiseF = { 0.78, 0.95 }, TransitT = { 0.20, 0.90 } },
    },

    Gacha = {                       -- Phase 4
        Rarities = { common = 70, rare = 25, epic = 5 },  -- integer weights
        Pity     = 20,              -- integer: pity limit, the guarantee applies within this many pulls (spec 13, Phase 4)
    },

    Wheel = {
        -- Ticket Wheel: how often each prize comes up (relative weights by tickets; a prize with no segment on the wheel,
        -- Config.Wheel.Segments, is never picked). The defaults pay ~5.3 tickets a spin.
        Weights = { [1] = 350, [2] = 250, [3] = 120, [5] = 120, [10] = 90, [25] = 45, [50] = 20, [100] = 5 },
    },

    Chaser = {
        -- Lucky Loop: how often each prize comes up (relative weights; `jackpot` = the JACKPOT lamp, the numbers = the lamps paying
        -- that many tickets, 0 = an empty lamp). The defaults pay ~6 tickets a play with the jackpot (Config.Chaser.Jackpot) about
        -- every 65 plays. A prize with no lamp on the ring (Config.Chaser.Values) is never picked.
        Weights = { [0] = 540, [2] = 220, [5] = 110, [10] = 75, [25] = 40, jackpot = 15 },
    },

    Love = {
        -- a couple's two levels come from a hash of their identifiers, the date and this salt: the same two people get the same
        -- result all day. Change it to reshuffle every couple.
        Salt = 'aty-arcade-love-v1',
    },
}
