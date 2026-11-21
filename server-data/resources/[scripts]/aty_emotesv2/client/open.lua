RegisterNetEvent("QBCore:Client:OnPlayerLoaded", function()
    Wait(1000)
    local WalkStyle = GetResourceKvpString("walkstyle") or "Defaultmale"
    local Expression = GetResourceKvpString("expression") or "Neverblink"

    SetWalkingStyle(WalkStyle)
    SetPedExpression(Expression)
end)

RegisterNetEvent("esx:playerLoaded", function()
    Wait(1000)
    local WalkStyle = GetResourceKvpString("walkstyle") or "Defaultmale"
    local Expression = GetResourceKvpString("expression") or "Neverblink"

    SetWalkingStyle(WalkStyle)
    SetPedExpression(Expression)
end)

RegisterNetEvent("hospital:client:Revive", function()
    local WalkStyle = GetResourceKvpString("walkstyle") or "Defaultmale"
    local Expression = GetResourceKvpString("expression") or "Neverblink"

    SetWalkingStyle(WalkStyle)
    SetPedExpression(Expression)
end)

RegisterNetEvent("esx_ambulancejob:revive", function()
    local WalkStyle = GetResourceKvpString("walkstyle") or "Defaultmale"
    local Expression = GetResourceKvpString("expression") or "Neverblink"

    SetWalkingStyle(WalkStyle)
    SetPedExpression(Expression)
end)