-- Paste into ox_inventory/data/items.lua (inside the return { ... } table); icon -> ox_inventory/web/images/
-- Same name as Config.Tablet.Item. server.export is required: on newer qb-core the usable item registry is a table,
-- so ox_inventory's qb bridge cannot call the item. consume = 0: the tablet is not used up.

return {   -- copy the entry below (without this wrapper) into the file above
    ['tattoo_tablet'] = { label = 'Tattoo Tablet', weight = 500, stack = false, close = true, consume = 0, description = 'Tattoo orders, catalog and session panel.', server = { export = 'velthir_tatto.useTablet' } },
}
