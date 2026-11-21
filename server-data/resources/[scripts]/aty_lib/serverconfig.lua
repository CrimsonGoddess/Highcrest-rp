ServerConfig = {
    DiscordBotToken = "YOUR_DISCORD_BOT_TOKEN",
    ScreenshotMethod = "discord", -- discord or "fivemanage"
    FivemanageToken = "YOUR_TOKEN",
    DiscordWebhook = "YOUR_WEBHOOK",

    -- Only used when no framework (es_extended / qb-core) is running. Where GetPlayerJob gets a job from:
    -- "none"        no job (GetPlayerJob returns nil)
    -- "ace"         ACE permissions: add_ace group.police aty_lib.job.police allow, plus aty_lib.job.police.<grade> for grades above 0
    -- "identifiers" the Identifiers table below, keyed by the IdentifierType identifier
    -- "export"      exports[Export.resource][Export.name](source) returning { name, label, grade, gradeLabel, onDuty }
    Standalone = {
        JobSource = "none",
        DefaultOnDuty = true,
        Jobs = {
            -- police = { label = "Police", grades = { [0] = "Officer", [1] = "Sergeant", [2] = "Chief" } },
        },
        IdentifierType = "license",
        Identifiers = {
            -- ["license:0123456789abcdef"] = { job = "police", grade = 0 },
        },
        Export = { resource = "", name = "" },
    },
}