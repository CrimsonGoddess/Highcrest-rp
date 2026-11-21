-- Server-only settings (spec section 4.7). This file is loaded as a server script only,
-- so webhook URLs never reach clients.
ServerConfig = {
    Webhooks = { Rewards = '', Violations = '', Admin = '' }, -- string: Discord webhook, empty = off
    LogRetentionDays = 30,
}
