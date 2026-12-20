local productsById, stock = {}, {}
local function productId(product, index) return product.id or (product.name .. '_' .. tostring(index)) end

for index, product in ipairs(Config.Products) do
    local id = productId(product, index)
    productsById[id] = product
    stock[id] = tonumber(product.stock) or -1
end

local function getPrice(product)
    local discount = math.max(0, math.min(90, tonumber(Config.GlobalDiscountPercent) or 0))
    return math.floor((tonumber(product.price) or 0) * (100 - discount) / 100)
end

RegisterNetEvent('m10_phone_store:purchase', function(requested, payment)
    local src = source
    if type(requested) ~= 'table' or (payment ~= 'cash' and payment ~= 'bank') then return end
    if not Config.Payment[payment] then
        TriggerClientEvent('m10_phone_store:result', src, false, 'That payment method is unavailable.')
        return
    end

    local lines, total, lineCount = {}, 0, 0
    for id, rawQty in pairs(requested) do
        lineCount = lineCount + 1
        local product = productsById[id]
        local qty = tonumber(rawQty)
        if not product or not qty or qty < 1 or qty > (Config.MaxQuantityPerItem or 20) or qty % 1 ~= 0 then
            TriggerClientEvent('m10_phone_store:result', src, false, 'Your basket contains an invalid product or quantity.')
            return
        end
        if Config.EnableStock and stock[id] and stock[id] >= 0 and stock[id] < qty then
            TriggerClientEvent('m10_phone_store:result', src, false, ('Not enough stock for %s.'):format(product.label))
            return
        end
        local price = getPrice(product)
        lines[#lines + 1] = { id = id, item = product.name, qty = qty }
        total = total + price * qty
    end

    if lineCount == 0 or lineCount > (Config.MaxCartLines or 30) then
        TriggerClientEvent('m10_phone_store:result', src, false, 'Your basket is empty or too large.')
        return
    end
    if M10GetBalance(src, payment) < total then
        TriggerClientEvent('m10_phone_store:result', src, false, 'You do not have enough funds.')
        return
    end
    if not M10RemoveMoney(src, payment, total) then
        TriggerClientEvent('m10_phone_store:result', src, false, 'Payment could not be processed. Check your framework settings.')
        return
    end

    local delivered = {}
    for _, line in ipairs(lines) do
        local ok = M10AddItem(src, line.item, line.qty)
        if not ok then
            -- Best-effort rollback for already delivered items, if supported by the inventory adapter.
            for _, previous in ipairs(delivered) do
                if M10Inventory == 'ox_inventory' then
                    pcall(function() exports.ox_inventory:RemoveItem(src, previous.item, previous.qty) end)
                end
            end
            M10RefundMoney(src, payment, total)
            TriggerClientEvent('m10_phone_store:result', src, false, 'Item delivery failed. Your payment was refunded.')
            return
        end
        delivered[#delivered + 1] = line
    end

    if Config.EnableStock then
        for _, line in ipairs(lines) do
            if stock[line.id] and stock[line.id] >= 0 then stock[line.id] = stock[line.id] - line.qty end
        end
    end
    TriggerClientEvent('m10_phone_store:result', src, true, ('Order complete - %s'):format(('£%s'):format(total)))
end)
