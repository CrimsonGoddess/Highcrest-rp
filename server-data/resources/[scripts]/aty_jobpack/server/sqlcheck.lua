Citizen.CreateThread(function()
    while modules == nil do 
        modules = exports["aty_lib"]:getModules()
        if modules then
            shared = exports["aty_lib"]:getShared()
        end
        Wait(100) 
    end
    
    modules.prin("^3[aty_jobpack]^7 Checking database tables...")
    
    -- Check if aty_jobpack table exists
    local tableExists = modules.ExecuteSql([[
        SELECT COUNT(*) as count 
        FROM information_schema.tables 
        WHERE table_schema = DATABASE() 
        AND table_name = 'aty_jobpack'
    ]], {})
    
    -- ExecuteSql returns an array, so we need to check the first element
    local tableCount = 0
    if tableExists and type(tableExists) == "table" then
        if tableExists[1] and tableExists[1].count then
            tableCount = tableExists[1].count
        elseif tableExists.count then
            tableCount = tableExists.count
        end
    end
    
    if tableCount > 0 then
        modules.prin("^2[aty_jobpack]^7 Database table 'aty_jobpack' already exists.")
    else
        modules.prin("^3[aty_jobpack]^7 Table 'aty_jobpack' not found. Creating...")
        
        -- Create the table
        local success = modules.ExecuteSql([[
            CREATE TABLE IF NOT EXISTS `aty_jobpack` (
                `id` INT(11) NOT NULL AUTO_INCREMENT,
                `identifier` VARCHAR(50) NOT NULL,
                `name` VARCHAR(100) NOT NULL,
                `experience` INT(11) DEFAULT 0,
                `totalEarnings` INT(11) DEFAULT 0,
                `currentStreak` INT(11) DEFAULT 0,
                `owned_trucks` LONGTEXT DEFAULT NULL,
                `missionHistory` LONGTEXT DEFAULT NULL,
                `achievements` LONGTEXT DEFAULT NULL,
                `jobStats` LONGTEXT DEFAULT NULL,
                `dailyEarnings` LONGTEXT DEFAULT NULL,
                `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                PRIMARY KEY (`id`),
                UNIQUE KEY `identifier` (`identifier`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        ]], {})
        
        if success then
            modules.prin("^2[aty_jobpack]^7 Table 'aty_jobpack' created successfully!")
        else
            modules.prin("^1[aty_jobpack]^7 ERROR: Failed to create table 'aty_jobpack'!")
        end
    end
    
    -- Verify all required columns exist
    local columns = modules.ExecuteSql([[
        SELECT COLUMN_NAME 
        FROM information_schema.COLUMNS 
        WHERE TABLE_SCHEMA = DATABASE() 
        AND TABLE_NAME = 'aty_jobpack'
    ]], {})
    
    if columns then
        local requiredColumns = {
            'id', 'identifier', 'name', 'experience', 'totalEarnings', 
            'currentStreak', 'owned_trucks', 'missionHistory', 'achievements', 'jobStats',
            'dailyEarnings'
        }
        
        local existingColumns = {}
        for _, col in ipairs(columns) do
            existingColumns[col.COLUMN_NAME] = true
        end
        
        local missingColumns = {}
        for _, reqCol in ipairs(requiredColumns) do
            if not existingColumns[reqCol] then
                table.insert(missingColumns, reqCol)
            end
        end
        
        if #missingColumns > 0 then
            modules.prin("^3[aty_jobpack]^7 Missing columns detected: " .. table.concat(missingColumns, ", "))
            
            -- Add missing columns
            for _, colName in ipairs(missingColumns) do
                local alterQuery = ""
                
                if colName == 'totalEarnings' then
                    alterQuery = "ALTER TABLE `aty_jobpack` ADD COLUMN `totalEarnings` INT(11) DEFAULT 0"
                elseif colName == 'currentStreak' then
                    alterQuery = "ALTER TABLE `aty_jobpack` ADD COLUMN `currentStreak` INT(11) DEFAULT 0"
                elseif colName == 'owned_trucks' then
                    alterQuery = "ALTER TABLE `aty_jobpack` ADD COLUMN `owned_trucks` LONGTEXT DEFAULT NULL"
                elseif colName == 'missionHistory' then
                    alterQuery = "ALTER TABLE `aty_jobpack` ADD COLUMN `missionHistory` LONGTEXT DEFAULT NULL"
                elseif colName == 'achievements' then
                    alterQuery = "ALTER TABLE `aty_jobpack` ADD COLUMN `achievements` LONGTEXT DEFAULT NULL"
                elseif colName == 'jobStats' then
                    alterQuery = "ALTER TABLE `aty_jobpack` ADD COLUMN `jobStats` LONGTEXT DEFAULT NULL"
                elseif colName == 'dailyEarnings' then
                    alterQuery = "ALTER TABLE `aty_jobpack` ADD COLUMN `dailyEarnings` LONGTEXT DEFAULT NULL"
                end
                
                if alterQuery ~= "" then
                    local success = modules.ExecuteSql(alterQuery, {})
                    if success then
                        modules.prin("^2[aty_jobpack]^7 Column '" .. colName .. "' added successfully!")
                    else
                        modules.prin("^1[aty_jobpack]^7 ERROR: Failed to add column '" .. colName .. "'!")
                    end
                end
            end
        else
            modules.prin("^2[aty_jobpack]^7 All required columns are present.")
        end
    end
    
    modules.prin("^2[aty_jobpack]^7 Database check completed successfully!")
end)
