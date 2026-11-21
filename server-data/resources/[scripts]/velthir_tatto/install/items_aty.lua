-- Paste into aty_inventory/data/items.lua (inside the return { ... } table); icon -> aty_inventory/ui/images/
-- usable + consume = false: the tablet is not used up.

return {   -- copy the entry below (without this wrapper) into the file above
    tattoo_tablet = { label = 'Tattoo Tablet', weight = 500, stack = false, category = 'tool', usable = true, consume = false, description = 'Tattoo orders, catalog and session panel.' },
}
