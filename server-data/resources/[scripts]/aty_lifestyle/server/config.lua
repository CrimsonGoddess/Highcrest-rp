-- Server-only settings (never sent to clients).
ServerConfig = {}

ServerConfig.WebhookName = 'ATY Lifestyle'

-- Discord webhook URLs ('' = off).
ServerConfig.Webhooks = {
    wager = '',        -- stakes at or above WagerThreshold
    bet = '',          -- betting pools at or above BetThreshold
    tournament = '',   -- created / finished
    art = '',          -- artwork reports and removals
    admin = '',        -- admin actions
    flag = '',         -- suspicious input
}

ServerConfig.WagerThreshold = 5000
ServerConfig.BetThreshold = 10000
