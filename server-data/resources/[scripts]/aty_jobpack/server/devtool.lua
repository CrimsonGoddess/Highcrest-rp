if not Config.DevTool then return end

RegisterNetEvent("aty_jobpack:devtool:saveDumpster", function(coords)
    local source = source
    local resourceName = GetCurrentResourceName()
    local fileName = "dumps.lua"
    
    local lineToAdd = string.format("   vector4(%.2f, %.2f, %.2f, %.2f),\n", coords.x, coords.y, coords.z, coords.w)
    
    local currentContent = LoadResourceFile(resourceName, fileName)
    
    local newContent = ""
    
    if not currentContent or currentContent == "" then
        newContent = "dumpLocations = {\n" .. lineToAdd
    
    else
        local content = currentContent:gsub("%s*inv%s*$", "")
        newContent = currentContent .. lineToAdd
    end
    
    SaveResourceFile(resourceName, fileName, newContent, -1)
end)
