ClientFramework = 'standalone'
ClientESX, ClientQB = nil, nil

CreateThread(function()
    local wanted = string.lower(Config.Framework or 'auto')
    if wanted == 'esx' or (wanted == 'auto' and GetResourceState('es_extended') == 'started') then
        ClientFramework = 'esx'
        pcall(function() ClientESX = exports['es_extended']:getSharedObject() end)
    elseif wanted == 'qbox' or (wanted == 'auto' and GetResourceState('qbx_core') == 'started') then
        ClientFramework = 'qbox'
        pcall(function() ClientQB = exports['qb-core']:GetCoreObject() end)
    elseif wanted == 'qb' or (wanted == 'auto' and GetResourceState('qb-core') == 'started') then
        ClientFramework = 'qb'
        pcall(function() ClientQB = exports['qb-core']:GetCoreObject() end)
    elseif wanted == 'custom' then
        ClientFramework = 'custom'
    end
end)

function M10Notify(message, kind)
    if ClientFramework == 'esx' and ClientESX then
        ClientESX.ShowNotification(message)
    elseif (ClientFramework == 'qb' or ClientFramework == 'qbox') and ClientQB then
        ClientQB.Functions.Notify(message, kind or 'primary')
    else
        BeginTextCommandThefeedPost('STRING')
        AddTextComponentSubstringPlayerName(message)
        EndTextCommandThefeedPostTicker(false, false)
    end
end
