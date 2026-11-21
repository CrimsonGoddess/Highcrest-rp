-- Finish -> SetVehicleModColor_1/_2 paint type (0 Normal, 1 Metallic, 2 Pearl, 3 Matte, 4 Metal, 5 Chrome).
-- 'satin' has no native equivalent and maps to 4 (brushed metal): confirm the look in game.
Config.PaintFinishes = {
    gloss    = { type = 0, labelKey = 'fin_gloss',    descKey = 'fin_desc_gloss' },
    metallic = { type = 1, labelKey = 'fin_metallic', descKey = 'fin_desc_metallic' },
    pearl    = { type = 2, labelKey = 'fin_pearl',    descKey = 'fin_desc_pearl' },
    matte    = { type = 3, labelKey = 'fin_matte',    descKey = 'fin_desc_matte' },
    satin    = { type = 4, labelKey = 'fin_satin',    descKey = 'fin_desc_satin' },
    chrome   = { type = 5, labelKey = 'fin_chrome',   descKey = 'fin_desc_chrome' },
}

--[[
    Primary / secondary use a custom RGB (hex) with the finish's paint type.
    Pearlescent cannot take RGB, so every colour carries `pearl`: the GTA colour index used on the
    pearl channel (standard GTA vehicle colour list, e.g. 0 Metallic Black, 145 Metallic Purple).
    A colour without `pearl` is hidden from the pearl list.
]]
Config.PaintFamilies = {
    { id = 'black', labelKey = 'fam_black', colors = {
        { id = 'b1', nameKey = 'col_b1', finish = 'metallic', hex = '#121318', price = 250, pearl = 0 },
        { id = 'b2', nameKey = 'col_b2', finish = 'metallic', hex = '#2b2d33', price = 350, pearl = 1 },
        { id = 'b3', nameKey = 'col_b3', finish = 'matte', hex = '#3b3d42', price = 350, pearl = 10, sale = 20 },
        { id = 'b4', nameKey = 'col_b4', finish = 'satin', hex = '#26282d', price = 420, pearl = 11 },
        { id = 'b5', nameKey = 'col_b5', finish = 'pearl', hex = '#171826', price = 600, pearl = 142 },
        { id = 'b6', nameKey = 'col_b6', finish = 'chrome', hex = '#1d1e22', price = 1200, pearl = 118 },
        { id = 'k1', nameKey = 'col_k1', finish = 'gloss', hex = '#0b0b0d', price = 250, pearl = 12 },
        { id = 'k2', nameKey = 'col_k2', finish = 'matte', hex = '#141416', price = 300, pearl = 147 },
    }},
    { id = 'silver', labelKey = 'fam_silver', colors = {
        { id = 's1', nameKey = 'col_s1', finish = 'metallic', hex = '#b9bec6', price = 300, pearl = 4 },
        { id = 's2', nameKey = 'col_s2', finish = 'metallic', hex = '#8d939b', price = 350, pearl = 6 },
        { id = 's3', nameKey = 'col_s3', finish = 'matte', hex = '#6f747b', price = 380, pearl = 13 },
        { id = 's4', nameKey = 'col_s4', finish = 'satin', hex = '#a7abb1', price = 420, pearl = 119 },
        { id = 's5', nameKey = 'col_s5', finish = 'chrome', hex = '#cfd3d8', price = 1200, pearl = 120, sale = 15 },
        { id = 's6', nameKey = 'col_s6', finish = 'gloss', hex = '#5d6066', price = 300, pearl = 3 },
        { id = 's7', nameKey = 'col_s7', finish = 'gloss', hex = '#9fa3a8', price = 300, pearl = 14 },
        { id = 's8', nameKey = 'col_s8', finish = 'metallic', hex = '#7e8a99', price = 350, pearl = 5 },
    }},
    { id = 'white', labelKey = 'fam_white', colors = {
        { id = 'w1', nameKey = 'col_w1', finish = 'gloss', hex = '#eceef1', price = 250, pearl = 111 },
        { id = 'w2', nameKey = 'col_w2', finish = 'metallic', hex = '#f4f5f7', price = 300, pearl = 112 },
        { id = 'w3', nameKey = 'col_w3', finish = 'pearl', hex = '#e6e1d6', price = 650, pearl = 107 },
        { id = 'w4', nameKey = 'col_w4', finish = 'matte', hex = '#d6d1c4', price = 380, pearl = 121 },
        { id = 'w5', nameKey = 'col_w5', finish = 'gloss', hex = '#efe6cf', price = 300, pearl = 106 },
        { id = 'w6', nameKey = 'col_w6', finish = 'satin', hex = '#e9ecef', price = 420, pearl = 131 },
    }},
    { id = 'red', labelKey = 'fam_red', colors = {
        { id = 'c2', nameKey = 'col_c2', finish = 'gloss', hex = '#c8102e', price = 400, pearl = 28 },
        { id = 'c8', nameKey = 'col_c8', finish = 'metallic', hex = '#5e1224', price = 450, pearl = 34 },
        { id = 'r1', nameKey = 'col_r1', finish = 'metallic', hex = '#b5121b', price = 450, pearl = 29 },
        { id = 'r2', nameKey = 'col_r2', finish = 'pearl', hex = '#9c0f1f', price = 700, pearl = 35 },
        { id = 'r3', nameKey = 'col_r3', finish = 'matte', hex = '#c22a1e', price = 420, pearl = 150 },
        { id = 'r4', nameKey = 'col_r4', finish = 'metallic', hex = '#4a0d16', price = 450, pearl = 143 },
        { id = 'r5', nameKey = 'col_r5', finish = 'gloss', hex = '#e0301e', price = 400, pearl = 30 },
        { id = 'r6', nameKey = 'col_r6', finish = 'satin', hex = '#7a1018', price = 480, pearl = 40 },
    }},
    { id = 'orange', labelKey = 'fam_orange', colors = {
        { id = 'c5', nameKey = 'col_c5', finish = 'pearl', hex = '#ff7a3d', price = 700, pearl = 36, sale = 25 },
        { id = 'c6', nameKey = 'col_c6', finish = 'matte', hex = '#e2d43b', price = 420, pearl = 89 },
        { id = 'o1', nameKey = 'col_o1', finish = 'gloss', hex = '#ff6a00', price = 400, pearl = 38 },
        { id = 'o2', nameKey = 'col_o2', finish = 'metallic', hex = '#ff8c1a', price = 450, pearl = 138 },
        { id = 'o3', nameKey = 'col_o3', finish = 'gloss', hex = '#f5d300', price = 400, pearl = 88 },
        { id = 'o4', nameKey = 'col_o4', finish = 'metallic', hex = '#d9c75a', price = 450, pearl = 91 },
        { id = 'o5', nameKey = 'col_o5', finish = 'chrome', hex = '#c9a227', price = 1400, pearl = 158 },
        { id = 'o6', nameKey = 'col_o6', finish = 'satin', hex = '#b08d3c', price = 900, pearl = 159 },
    }},
    { id = 'green', labelKey = 'fam_green', colors = {
        { id = 'c4', nameKey = 'col_c4', finish = 'gloss', hex = '#3fbf3f', price = 400, pearl = 53 },
        { id = 'c7', nameKey = 'col_c7', finish = 'metallic', hex = '#25a99c', price = 450, pearl = 54 },
        { id = 'g1', nameKey = 'col_g1', finish = 'metallic', hex = '#0f3d24', price = 450, pearl = 50 },
        { id = 'g2', nameKey = 'col_g2', finish = 'gloss', hex = '#7ed321', price = 400, pearl = 55 },
        { id = 'g3', nameKey = 'col_g3', finish = 'matte', hex = '#556b2f', price = 420, pearl = 52 },
        { id = 'g4', nameKey = 'col_g4', finish = 'metallic', hex = '#1d6f5c', price = 450, pearl = 51 },
        { id = 'g5', nameKey = 'col_g5', finish = 'matte', hex = '#a7d8b8', price = 420, pearl = 151 },
        { id = 'g6', nameKey = 'col_g6', finish = 'metallic', hex = '#1c3b2a', price = 450, pearl = 49 },
    }},
    { id = 'blue', labelKey = 'fam_blue', colors = {
        { id = 'c3', nameKey = 'col_c3', finish = 'metallic', hex = '#1e4f8f', price = 450, pearl = 64 },
        { id = 'u1', nameKey = 'col_u1', finish = 'metallic', hex = '#1a2a5c', price = 450, pearl = 61 },
        { id = 'u2', nameKey = 'col_u2', finish = 'metallic', hex = '#3d7bd9', price = 450, pearl = 67 },
        { id = 'u3', nameKey = 'col_u3', finish = 'gloss', hex = '#1f4fff', price = 400, pearl = 70 },
        { id = 'u4', nameKey = 'col_u4', finish = 'metallic', hex = '#0b5ed7', price = 450, pearl = 73 },
        { id = 'u5', nameKey = 'col_u5', finish = 'gloss', hex = '#6fb6ff', price = 400, pearl = 74 },
        { id = 'u6', nameKey = 'col_u6', finish = 'matte', hex = '#121a3a', price = 420, pearl = 141 },
        { id = 'u7', nameKey = 'col_u7', finish = 'pearl', hex = '#4aa8d8', price = 700, pearl = 68 },
    }},
    { id = 'purple', labelKey = 'fam_purple', colors = {
        { id = 'c1', nameKey = 'col_c1', finish = 'metallic', hex = '#2e2c58', price = 450, pearl = 145 },
        { id = 'p1', nameKey = 'col_p1', finish = 'metallic', hex = '#3b2a6b', price = 450, pearl = 71 },
        { id = 'p2', nameKey = 'col_p2', finish = 'pearl', hex = '#26173f', price = 700, pearl = 148 },
        { id = 'p3', nameKey = 'col_p3', finish = 'matte', hex = '#4b2a6b', price = 420, pearl = 149 },
        { id = 'p4', nameKey = 'col_p4', finish = 'gloss', hex = '#ff2f8e', price = 400, pearl = 135 },
        { id = 'p5', nameKey = 'col_p5', finish = 'gloss', hex = '#ff8a80', price = 400, pearl = 136 },
        { id = 'p6', nameKey = 'col_p6', finish = 'metallic', hex = '#ff4fa3', price = 450, pearl = 137 },
        { id = 'p7', nameKey = 'col_p7', finish = 'metallic', hex = '#5a3d8a', price = 450, pearl = 72 },
    }},
    { id = 'brown', labelKey = 'fam_brown', colors = {
        { id = 'n1', nameKey = 'col_n1', finish = 'metallic', hex = '#4b2e1f', price = 450, pearl = 96 },
        { id = 'n2', nameKey = 'col_n2', finish = 'metallic', hex = '#7a4a26', price = 450, pearl = 98 },
        { id = 'n3', nameKey = 'col_n3', finish = 'gloss', hex = '#8a4b2a', price = 400, pearl = 104 },
        { id = 'n4', nameKey = 'col_n4', finish = 'matte', hex = '#c49a6c', price = 420, pearl = 105 },
        { id = 'n5', nameKey = 'col_n5', finish = 'matte', hex = '#b59a6a', price = 420, pearl = 154 },
        { id = 'n6', nameKey = 'col_n6', finish = 'metallic', hex = '#8c6a3f', price = 450, pearl = 90 },
        { id = 'n7', nameKey = 'col_n7', finish = 'matte', hex = '#4e4234', price = 420, pearl = 155 },
    }},
    { id = 'custom', labelKey = 'fam_custom', custom = true },
}

-- Channels that take a GTA colour index (the colour's `pearl`) instead of RGB: no custom colours there.
Config.IndexChannels = { pearl = true, wheel = true, interior = true, dashboard = true }
Config.PaintChannelPrice = { primary = 1.0, secondary = 0.8, pearl = 1.2, wheel = 0.6, interior = 0.7, dashboard = 0.5 }

-- Chameleon paints: GTA colour indices first .. first+count-1, set on primary and secondary.
-- The PC game does not ship them: they need a streamed chameleon paint pack (carcols_gen9.meta +
-- carmodcols_gen9.meta as CARCOLS_GEN9_FILE / CARMODCOLS_GEN9_FILE, plus vehicle_paint_ramps.ytd).
-- Without one every index renders the same flat colour. Turn this on once a pack is installed and
-- set `first` / `count` to the colour ids that pack defines (on b2612+ packs usually start at 223).
Config.Chameleon = { enabled = false, first = 223, count = 16, price = 2500 }
