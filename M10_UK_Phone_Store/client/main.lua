local spawnedPeds, spawnedBlips = {}, {}

local function openStore(shop)
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        brand = Config.Brand,
        shop = shop,
        products = Config.Products,
        payment = Config.Payment,
        discount = Config.GlobalDiscountPercent or 0
    })
end

CreateThread(function()
    for _, shop in ipairs(Config.Shops) do
        local coords = shop.coords
        local model = joaat(shop.ped or 's_m_m_shop_high')
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(25) end

        local ped = CreatePed(0, model, coords.x, coords.y, coords.z - 1.0, coords.w, false, true)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        if shop.scenario and shop.scenario ~= '' then
            TaskStartScenarioInPlace(ped, shop.scenario, 0, true)
        end
        spawnedPeds[#spawnedPeds + 1] = ped

        exports.ox_target:addLocalEntity(ped, {{
            name = 'm10_phone_store_' .. shop.id,
            icon = shop.targetIcon or 'fa-solid fa-mobile-screen-button',
            label = shop.targetLabel or 'Browse phone store',
            distance = 2.0,
            onSelect = function() openStore(shop) end
        }})
        SetModelAsNoLongerNeeded(model)

        if Config.Blip.enabled then
            local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
            SetBlipSprite(blip, Config.Blip.sprite)
            SetBlipColour(blip, Config.Blip.colour)
            SetBlipScale(blip, Config.Blip.scale)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString(shop.label or Config.Blip.label)
            EndTextCommandSetBlipName(blip)
            spawnedBlips[#spawnedBlips + 1] = blip
        end
    end
end)

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    cb({ ok = true })
end)

RegisterNUICallback('purchase', function(data, cb)
    TriggerServerEvent('m10_phone_store:purchase', data.cart, data.payment)
    cb({ ok = true })
end)

RegisterNetEvent('m10_phone_store:result', function(success, message)
    M10Notify(message, success and 'success' or 'error')
    SendNUIMessage({ action = success and 'purchaseSuccess' or 'purchaseFailed', message = message })
end)

RegisterCommand('m10storeclose', function()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end, false)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    SetNuiFocus(false, false)
    for _, ped in ipairs(spawnedPeds) do
        if DoesEntityExist(ped) then DeleteEntity(ped) end
    end
    for _, blip in ipairs(spawnedBlips) do RemoveBlip(blip) end
end)
