# M10 UK Phone Store — V2.0.0

**By M10 Development**  
A premium, red-and-white UK mobile retail NUI resource for FiveM, packaged for distribution through Tebex.

## Features
- Custom M10 UK Phone Store NUI.
- `ox_target` NPC interaction.
- Multiple configurable shop branches and map blips.
- Product categories and live search.
- Featured products and configurable global discount.
- Shopping bag with quantity controls.
- Cash and bank checkout.
- Server-side catalog, quantity, payment and stock validation.
- Configurable product list, prices, descriptions and stock.
- Framework/inventory bridge files for server-specific compatibility.

## Dependencies
- FiveM server with OneSync recommended.
- `ox_target`.
- A supported framework and inventory adapter for payment and item delivery.

## Installation
1. Extract `M10_UK_Phone_Store` into your server's `resources` directory.
2. Edit `config.lua` and set each shop's `coords` to the desired `vector4(x, y, z, heading)`.
3. Make sure the configured product item names exist in your inventory.
4. Ensure your framework and inventory before this resource.
5. Add to `server.cfg`:
   ```cfg
   ensure ox_target
   ensure M10_UK_Phone_Store
   ```

## Framework and inventory support
The bridge includes common paths for ESX, QBCore/Qbox, ox_inventory, qb-inventory and lj-inventory. Other inventories (including QS, Codem and Core) have different export signatures between versions and server setups. Configure their documented server-side item-add function in `server/bridge.lua`; do not assume a generic export will work across every version.

`Config.Framework = 'auto'` attempts to detect ESX, QBCore or Qbox. `Config.Inventory = 'auto'` detects ox_inventory, qb-inventory or lj-inventory. Set explicit values if your server runs multiple inventory resources.

Standalone mode provides the interface and target, but requires a custom money and item-delivery adapter before purchases can complete.

## Add products
Add an entry to `Config.Products`:
```lua
{
    name = 'phone',
    label = 'Example Smartphone',
    category = 'Phones',
    price = 850,
    stock = -1, -- -1 means unlimited
    description = 'A description shown in the shop.',
    image = '',
    featured = true
}
```
Each product must have a unique generated ID. If you have two entries with the same inventory item name, give each a unique explicit `id` and be aware both entries deliver the same inventory item.

## Add shop branches
Add another entry to `Config.Shops`:
```lua
{
    id = 'paleto',
    label = 'M10 UK Phone Store - Paleto',
    coords = vector4(0.0, 0.0, 0.0, 0.0),
    ped = 's_m_m_shop_high',
    scenario = 'WORLD_HUMAN_STAND_IMPATIENT',
    targetLabel = 'Browse M10 Phone Store',
    targetIcon = 'fa-solid fa-mobile-screen-button'
}
```

## Tebex release checklist
Before publishing:
- Test on a clean server with the exact framework and inventory versions you intend to advertise.
- Configure real shop coordinates and valid item names.
- Add your own product images and ensure you have rights to distribute them.
- Test cash/bank payment, full inventory, invalid product requests, and stock limits.
- Add your Tebex terms, support Discord, version notes and license terms.
- Do not advertise compatibility with an adapter until it has been tested on that version.

## Branding and licensing
Resource branding: **M10 UK Phone Store**  
Developer: **M10 Development**  
Version: **2.0.0**

This package is an original M10-branded roleplay shop interface. It is not affiliated with or endorsed by Vodafone or any real-world mobile network.
