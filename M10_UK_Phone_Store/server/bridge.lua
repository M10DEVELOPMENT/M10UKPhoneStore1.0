M10Framework = 'standalone'
M10Inventory = 'custom'
local ESX, QB

CreateThread(function()
    local f = string.lower(Config.Framework or 'auto')
    if f == 'esx' or (f == 'auto' and GetResourceState('es_extended') == 'started') then
        M10Framework = 'esx'
        pcall(function() ESX = exports['es_extended']:getSharedObject() end)
    elseif f == 'qbox' or (f == 'auto' and GetResourceState('qbx_core') == 'started') then
        M10Framework = 'qbox'
        pcall(function() QB = exports['qb-core']:GetCoreObject() end)
    elseif f == 'qb' or (f == 'auto' and GetResourceState('qb-core') == 'started') then
        M10Framework = 'qb'
        pcall(function() QB = exports['qb-core']:GetCoreObject() end)
    elseif f == 'custom' then
        M10Framework = 'custom'
    end

    local i = string.lower(Config.Inventory or 'auto')
    if i == 'auto' then
        if GetResourceState('ox_inventory') == 'started' then i = 'ox_inventory'
        elseif GetResourceState('qb-inventory') == 'started' then i = 'qb-inventory'
        elseif GetResourceState('lj-inventory') == 'started' then i = 'lj-inventory'
        else i = 'custom' end
    end
    M10Inventory = i
end)

function M10GetPlayer(src)
    if M10Framework == 'esx' and ESX then return ESX.GetPlayerFromId(src) end
    if (M10Framework == 'qb' or M10Framework == 'qbox') and QB then return QB.Functions.GetPlayer(src) end
    return nil
end

function M10GetBalance(src, account)
    local player = M10GetPlayer(src)
    if M10Framework == 'esx' and player then
        local key = account == 'cash' and 'money' or 'bank'
        local data = player.getAccount(key)
        return data and data.money or 0
    elseif (M10Framework == 'qb' or M10Framework == 'qbox') and player then
        local key = account == 'cash' and 'cash' or 'bank'
        return (player.PlayerData.money or {})[key] or 0
    end
    return 0
end

function M10RemoveMoney(src, account, amount)
    local player = M10GetPlayer(src)
    if M10Framework == 'esx' and player then
        if account == 'cash' then player.removeMoney(amount) else player.removeAccountMoney('bank', amount) end
        return true
    elseif (M10Framework == 'qb' or M10Framework == 'qbox') and player then
        return player.Functions.RemoveMoney(account, amount, 'm10-phone-store') == true
    end
    return false
end

function M10RefundMoney(src, account, amount)
    local player = M10GetPlayer(src)
    if M10Framework == 'esx' and player then
        if account == 'cash' then player.addMoney(amount) else player.addAccountMoney('bank', amount) end
        return true
    elseif (M10Framework == 'qb' or M10Framework == 'qbox') and player then
        player.Functions.AddMoney(account, amount, 'm10-phone-store-refund')
        return true
    end
    return false
end

function M10AddItem(src, item, count)
    if M10Inventory == 'ox_inventory' then
        return exports.ox_inventory:AddItem(src, item, count)
    elseif M10Inventory == 'qb-inventory' then
        local player = M10GetPlayer(src)
        if player then return player.Functions.AddItem(item, count, false, false, 'm10-phone-store') end
    elseif M10Inventory == 'lj-inventory' then
        local player = M10GetPlayer(src)
        if player then return player.Functions.AddItem(item, count, false, false, 'm10-phone-store') end
    elseif M10Framework == 'esx' then
        local player = M10GetPlayer(src)
        if player then player.addInventoryItem(item, count); return true end
    elseif M10Framework == 'qb' or M10Framework == 'qbox' then
        local player = M10GetPlayer(src)
        if player then return player.Functions.AddItem(item, count, false, false, 'm10-phone-store') end
    end

    -- Custom inventory adapter: implement your resource's server-side add-item export here.
    return false
end
