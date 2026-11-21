-- Loaded on the server only (never sent to clients).
SvConfig = {
    -- Tattoo jobs (purchase, removal). Empty = no log.
    Webhook = '',
    -- Custom tattoo PNGs are attached as files for moderation
    AttachCustomImages = true,
    -- Separate moderation channel (empty = Webhook)
    ModerationWebhook = '',
    BotName = 'Velthir Ink',
    -- Optional: change what the artist receives as commission (e.g. a job-boost script).
    -- function(src, amount) return newAmount end. The studio's share is not affected.
    CommissionBoost = nil,
}
