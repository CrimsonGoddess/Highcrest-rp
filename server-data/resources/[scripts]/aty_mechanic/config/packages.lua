-- A package sets a group of fields atomically. Only generic fields: performance indices
-- (category id -> index), induction (turbo) and wheels { type, index }. Missing options on a
-- vehicle are skipped when the package is resolved on the server.
Config.Packages = {
    kits = {
        { id = 'street', labelKey = 'pkg_street', descKey = 'pkgd_street', price = 12500,
          set = { engine = 2, susp = 1, brakes = 1, trans = 1, wheels = { type = 5, index = 10 } },
          stats = { spd = 1.7, acc = 2.1, hdl = 1.3, off = -1.3 } },
        { id = 'touge', labelKey = 'pkg_touge', descKey = 'pkgd_touge', price = 9800, sale = 15,
          set = { susp = 2, brakes = 2, trans = 2 },
          stats = { spd = 1.0, acc = 1.5, hdl = 1.9, off = -0.9 } },
        { id = 'rally', labelKey = 'pkg_rally', descKey = 'pkgd_rally', price = 8400,
          set = { susp = 0, armor = 2, wheels = { type = 4, index = 3 } },
          stats = { spd = 0.4, acc = 1.2, hdl = 0.3, off = 2.4, str = 0.9 } },
        { id = 'drag', labelKey = 'pkg_drag', descKey = 'pkgd_drag', price = 16800, lock = 3,
          set = { engine = 3, trans = 2, induction = true },
          stats = { spd = 2.6, acc = 2.9, hdl = -0.6, off = -1.6 } },
    },
    stages = {
        { id = 's1', labelKey = 'pkg_s1', descKey = 'pkgd_s1', price = 3200, set = { engine = 0, trans = 0 }, stats = { spd = 0.5, acc = 0.7 } },
        { id = 's2', labelKey = 'pkg_s2', descKey = 'pkgd_s2', price = 6400, set = { engine = 1, trans = 1 }, stats = { spd = 1.0, acc = 1.3 } },
        { id = 's3', labelKey = 'pkg_s3', descKey = 'pkgd_s3', price = 9900, set = { engine = 2, trans = 2, induction = true }, stats = { spd = 1.5, acc = 1.9, hdl = 0.2 } },
    },
}
Config.BundleDiscount = 0.10
