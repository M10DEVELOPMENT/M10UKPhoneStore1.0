Config = {}

Config.Debug = false

-- Framework: auto | esx | qb | qbox | standalone | custom
-- Inventory: auto | ox_inventory | qb-inventory | lj-inventory | qs-inventory | codem-inventory | core_inventory | custom
Config.Framework = 'auto'
Config.Inventory = 'auto'
Config.Target = 'ox_target'

Config.Brand = {
    name = 'M10 UK Phone Store',
    studio = 'M10 DEVELOPMENT',
    tagline = 'Your next connection starts here.',
    accent = '#e50920'
}

Config.Payment = { cash = true, bank = true }
Config.Currency = '£'
Config.MaxQuantityPerItem = 20
Config.MaxCartLines = 30

-- Stock is shared by all configured branches while the resource is running.
-- Set stock = -1 for unlimited stock.
Config.EnableStock = true

Config.Blip = {
    enabled = true,
    sprite = 459,
    colour = 1,
    scale = 0.72,
    label = 'M10 UK Phone Store'
}

-- Add products here. Item names must exist in the selected inventory.
-- image is an optional file name inside web/images/ (or leave it blank).
Config.Products = {
    { name = 'phone', label = 'Smartphone', category = 'Phones', price = 750, stock = -1, description = 'A modern everyday smartphone.', image = '', featured = true },
    { name = 'phone', label = 'Premium Smartphone', category = 'Phones', price = 1250, stock = -1, description = 'A premium handset for everyday use.', image = '', featured = true },
    { name = 'radio', label = 'Two-Way Radio', category = 'Accessories', price = 350, stock = -1, description = 'Stay connected on the move.', image = '', featured = false },
    { name = 'phone_battery', label = 'Replacement Battery', category = 'Accessories', price = 100, stock = -1, description = 'A replacement battery accessory.', image = '', featured = false },
    { name = 'phone', label = 'Budget Smartphone', category = 'Deals', price = 450, stock = -1, description = 'A reliable phone at a great price.', image = '', featured = false },
}

-- Configure as many branches as required.
Config.Shops = {
    {
        id = 'city_centre',
        label = 'M10 UK Phone Store',
        ped = 'a_m_m_prolhost_01',
        coords = vec4(320.41, -1340.07, 31.36, 138.86), -- CHANGE to your shop coordinates
        scenario = 'WORLD_HUMAN_STAND_IMPATIENT',
        targetLabel = 'Browse M10 Phone Store',
        targetIcon = 'fa-solid fa-mobile-screen-button'
    }
}

-- Discount applies to all products. Set to 0 for no discount.
Config.GlobalDiscountPercent = 0

-- Optional custom framework/inventory integration.
-- Edit the bridge functions in server/bridge.lua for your server's exports.
