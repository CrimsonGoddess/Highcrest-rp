Config = {
    Locale = 'en', -- 'en' | 'tr' | 'de' | 'fr' | 'es'
    GarbageModel = "trash",
    DevTool = false,
    Target = true,
    AchievementsEnabled = true,
    Markers = true,

    -- Caps how much a player can earn from these jobs per day. Counters live on
    -- the server, reset when the date changes and survive restarts.
    DailyLimits = {
        Enabled = false,   -- off by default so existing servers are unaffected
        TotalPerDay = 0,   -- across every job (0 = no combined cap)
        -- Keys must match mission.jobType exactly, otherwise the cap silently
        -- never applies. Valid types: trucker, garbage, farming, delivery, electrician.
        PerJob = {         -- per job type (0 or missing = no cap for that job)
            trucker     = 25000,
            garbage     = 15000,
            farming     = 12000,
            delivery    = 20000,
            electrician = 18000,
        },
        IncludeAchievements = false, -- also count achievement payouts towards the cap
    },

    Trucker = {
        JobEnabled = true,
        MenuCoords = vector3(1197.0474, -3253.5750, 7.0952),

        Ped = {
            enabled = true,
            model = "ig_floyd",
            coords = vector4(1197.0474, -3253.5750, 6.0952, 89.0493),
        },

        Blip = {
            enabled = true,
            sprite = 67,
            color = 3,
            scale = 0.8,
            name = "blip_trucker_job"
        },

        VehicleSpawnCoords = {
            vector4(1183.6078, -3245.8140, 6.0288, 90.2158),
            vector4(1183.7910, -3243.0696, 6.0288, 87.6675),
            vector4(1183.9509, -3240.0662, 6.0288, 88.3918),
            vector4(1184.0310, -3236.6772, 6.0288, 88.0880),
            vector4(1203.1241, -3231.4153, 5.9655, 357.8066),
            vector4(1198.9404, -3231.5298, 5.9662, 1.9914),
        },

        BoxSpawnCoords = {
            vector4(1183.0747, -3253.9053, 6.0152, 270.9384),
            vector4(1179.4626, -3253.5757, 6.0288, 88.3688),
            vector4(1179.1029, -3249.0972, 6.0288, 358.8843),
            vector4(1183.0966, -3248.8892, 6.0288, 267.2267)
        },

        Destinations = {
            vector4(94.2088, 305.2891, 110.0175, 66.8457),
            vector4(-1210.1992, -128.5684, 41.1607, 239.7841),
            vector4(-1527.3710, -427.7733, 35.4422, 322.8348),
            vector4(-491.7212, -950.3263, 23.9561, 315.5299),
            vector4(2568.0974, 476.1463, 108.5252, 359.0163),
        }
    },

    Delivery = {
        JobEnabled = true,
        MenuCoords = vector3(78.8301, 112.1952, 81.1682),

        Ped = {
            enabled = true,
            model = "s_m_m_ups_02",
            coords = vector4(78.8301, 112.1952, 80.1682, 157.5688),
        },

        Blip = {
            enabled = true,
            sprite = 85,
            color = 3,
            scale = 0.8,
            name = "blip_delivery_job"
        },

        VehicleModel = "boxville4",

        VehicleSpawnCoords = {
            vector4(72.9024, 118.2878, 79.1700, 158.0843),
            vector4(68.4461, 120.1548, 79.1279, 162.5834),
            vector4(64.1298, 121.9527, 79.1435, 158.2548),
            vector4(59.9061, 123.5488, 79.2424, 154.2049),
            vector4(68.5261, 100.9968, 79.0466, 68.0122),
            vector4(65.9753, 93.3071, 78.8657, 71.4660),
        },

        BoxSpawnCoords = {
            vector4(58.5668, 116.8467, 79.0910, 68.3690),
            vector4(60.3388, 120.7371, 79.1425, 339.4553),
            vector4(72.2143, 110.7630, 79.1109, 243.8329),
            vector4(70.0655, 124.5232, 79.1920, 63.1628),
        },

        Destinations = {
            vector3(175.64, -225.24, 53.19),
            vector3(-424.85, 22.66, 45.26),
            vector3(-477.38, 275.39, 82.30),
            vector3(-1046.23, 210.76, 62.57),
            vector3(-1217.42, 313.69, 70.27),
            vector3(-1114.21, -439.60, 35.42),
            vector3(-1422.90, -709.42, 23.61),
            vector3(-1256.42, -1078.38, 7.41),
            vector3(173.80, -2025.82, 17.33),
            vector3(329.12, -2068.52, 19.95),
            vector3(385.68, -1882.05, 25.04),
            vector3(488.64, -1499.22, 28.23),
            vector3(1146.08, -1000.11, 44.27),
            vector3(1175.95, -1377.93, 33.98),
            vector3(931.21, -2267.08, 30.83),
            vector3(951.77, -251.67, 66.58),
            vector3(1223.41, -390.25, 67.65),
        }
    },

    Electrician = {
        JobEnabled = true,
        VehicleModel = "utillitruck2",
        MenuCoords = vector3(528.0905, -1602.4742, 29.2137), -- Power station area

        Ped = {
            enabled = true,
            model = "s_m_y_construct_01",
            coords = vector4(528.0905, -1602.4742, 28.2137, 47.4183),
        },

        Blip = {
            enabled = true,
            sprite = 354,
            color = 3,
            scale = 0.8,
            name = "blip_electrician_job"
        },

        VehicleSpawnCoords = {
            vector4(532.0601, -1596.0818, 29.1534, 140.1011),
            vector4(524.6755, -1590.2058, 29.1086, 135.9632),
            vector4(514.9019, -1601.8429, 29.1247, 139.7890)
        },

        -- All repair points (trafficLamp excluded) - flat list
        RepairPoints = {
            -- Region 1: streetTrafo
            vector3(-36.64, -1576.98, 28.27),
            vector3(-37.84, -1575.96, 28.34),
            vector3(-51.49, -1564.98, 29.01),
            vector3(-76.74, -1585.12, 29.40),
            vector3(-81.40, -1581.54, 29.93),
            vector3(-99.31, -1566.62, 31.57),
            vector3(-95.57, -1511.24, 32.68),
            vector3(-91.95, -1531.08, 32.64),
            vector3(-92.98, -1530.25, 32.64),

            vector3(215.61, -143.31, 57.81),
            vector3(191.83, -160.41, 56.33),
            vector3(161.48, -140.09, 56.27),
            vector3(161.07, -141.33, 56.23),
            vector3(235.70, -178.97, 55.41),
            vector3(241.06, -151.21, 61.03),
            vector3(246.46, -148.52, 61.95),
            vector3(270.41, -150.07, 62.97),
            vector3(264.55, -154.22, 62.03),
            vector3(192.10, -222.57, 53.01),
            
            vector3(296.63, -348.98, 43.89),
            vector3(304.03, -329.47, 43.91),
            vector3(300.19, -339.19, 43.91),
            vector3(283.28, -333.03, 43.91),
            vector3(264.78, -326.09, 43.90),
            vector3(261.31, -337.36, 43.98),
            vector3(271.84, -383.02, 43.85),
            vector3(249.85, -376.96, 43.51),
            vector3(210.90, -361.19, 43.01),
            vector3(213.60, -336.56, 42.99),
            
            vector3(-3.33, -1379.31, 28.33),
            vector3(2.61, -1371.21, 28.63),
            vector3(-18.85, -1369.67, 28.60),
            vector3(-40.09, -1369.67, 28.60),
            vector3(-35.69, -1379.17, 28.33),
            vector3(-36.35, -1379.17, 28.33),
            vector3(-52.44, -1384.81, 28.29),
            vector3(-50.48, -1384.23, 28.30),
            vector3(-59.91, -1355.02, 28.38),
            vector3(-61.27, -1355.02, 28.38),
            vector3(-61.60, -1369.33, 28.62),

            vector3(709.88, -2139.19, 29.07),
            vector3(717.51, -2116.75, 28.19),
            vector3(714.65, -2155.95, 28.14),
            vector3(712.54, -2179.87, 28.15),
            vector3(710.46, -2203.75, 28.15),
            vector3(708.38, -2227.60, 28.18),
            vector3(737.19, -2197.56, 28.26),
            vector3(737.46, -2220.01, 28.28),
            vector3(737.58, -2221.11, 28.24),
            vector3(732.41, -2215.29, 28.28),
            vector3(735.74, -2242.63, 28.26),

            vector3(860.00, -2250.58, 29.41),
            vector3(868.73, -2252.68, 29.40),
            vector3(869.79, -2252.95, 29.49),
            vector3(910.03, -2236.12, 29.49),
            vector3(929.80, -2239.10, 29.48),
            vector3(930.02, -2236.98, 29.51),
            vector3(923.36, -2257.56, 29.42),
            vector3(931.85, -2215.27, 29.51),
            vector3(910.41, -2229.82, 29.49),
            vector3(910.21, -2230.94, 29.46),

            vector3(-1267.07, -1120.70, 6.36),
            vector3(-1271.44, -1091.18, 6.73),
            vector3(-1287.21, -1087.91, 6.14),
            vector3(-1275.80, -1067.92, 6.88),
            vector3(-1258.06, -1182.61, 5.21),
            vector3(-1247.58, -1156.90, 6.58),
            vector3(-1246.32, -1156.26, 6.60),
            vector3(-1221.50, -1182.29, 6.73),
            vector3(-1220.96, -1185.04, 6.70),
            vector3(-1212.89, -1136.32, 6.63),
            vector3(-1230.57, -1143.68, 6.68),
            vector3(-1236.16, -1124.48, 6.83),

            vector3(-1161.10, -214.38, 36.95),
            vector3(-1123.94, -224.62, 36.91),
            vector3(-1109.04, -211.81, 36.93),
            vector3(-1097.60, -204.89, 36.87),
            vector3(-1095.67, -180.45, 36.99),
            vector3(-1109.09, -140.89, 37.42),
            vector3(-1121.26, -153.21, 37.90),
            vector3(-1164.13, -130.29, 38.88),
            vector3(-1172.61, -141.76, 38.87),
            vector3(-1171.07, -142.90, 38.82),
            vector3(-1203.15, -125.07, 40.10),
            vector3(-1234.38, -73.64, 42.21),
            vector3(-1191.34, -97.75, 39.65),
        }
    },

    GasStation = {
        -- Incomplete: there is no client job/mission logic for this job yet, so enabling
        -- it only spawns an NPC that opens an empty menu. Left disabled until implemented.
        JobEnabled = false,
        MenuCoords = vector3(265.0593, -1262.6503, 29.2929),

        Ped = {
            enabled = true,
            model = "s_m_m_latswarm_01",
            coords = vector4(265.0593, -1262.6503, 28.2929, 222.0673),
        },

        Blip = {
            enabled = true,
            sprite = 361,
            color = 1,
            scale = 0.8,
            name = "blip_gas_station_job"
        },
    
        VehicleSpawnCoords = {
             vector4(264.9126, -1273.7441, 28.7188, 221.7820),
             vector4(258.9814, -1277.2952, 28.6946, 178.6186),
             vector4(253.9453, -1274.9669, 28.7299, 137.9863),
        }
    },

    Farming = {
        JobEnabled = true,
        MenuCoords = vector3(2416.2861, 4993.9175, 46.2333), -- Grapeseed

        Ped = {
            enabled = true,
            model = "cs_old_man2",
            coords = vector4(2416.2861, 4993.9175, 45.2333, 130.7397),
        },

        Blip = {
            enabled = true,
            sprite = 280,
            color = 25,
            scale = 0.8,
            name = "blip_farming_job"
        },

        VehicleSpawnCoords = {
             vector4(2412.1104, 4979.1250, 46.1152, 39.8292),
             vector4(2408.9111, 4975.6602, 45.9207, 46.6093),
             vector4(2391.3069, 4974.2510, 44.2988, 146.7571),
        },

        TractorModel = "tractor2",
        TrailerModel = "raketrailer",
        HarvesterModel = "tractor3",
        MaxSpeed = 15.0, -- km/h for working

        Fields = {
            [1] = {
                name = "Grapeseed Field 1",
                center = vector3(2260.0, 5100.0, 48.0),
                radius = 80.0,
                checkpoints = {
                    vector3(2294.60, 5067.00, 45.32),
                    vector3(2291.93, 5069.83, 45.55),
                    vector3(2288.36, 5073.41, 45.81),
                    vector3(2285.87, 5075.91, 45.96),
                    vector3(2279.17, 5082.73, 46.23),
                    vector3(2274.77, 5087.19, 46.51),
                    vector3(2271.32, 5090.68, 46.87),
                    vector3(2266.32, 5095.76, 47.47),
                    vector3(2259.32, 5102.69, 48.38),
                    vector3(2256.17, 5105.80, 49.09),
                    vector3(2252.11, 5109.76, 50.03),
                    vector3(2246.98, 5114.90, 51.34),
                    vector3(2241.51, 5120.25, 52.53),
                    vector3(2236.81, 5125.14, 53.28),
                    vector3(2233.49, 5128.57, 53.78),
                    vector3(2226.80, 5135.45, 54.50),
                }
            },
            [2] = {
                name = "Grapeseed Field 2",
                center = vector3(2545.0, 4380.0, 38.0),
                radius = 80.0,
                checkpoints = {
                    vector3(2528.73, 4395.27, 36.83),
                    vector3(2533.03, 4391.16, 37.23),
                    vector3(2536.99, 4387.33, 37.60),
                    vector3(2543.60, 4380.90, 37.97),
                    vector3(2550.29, 4374.32, 38.39),
                    vector3(2554.89, 4369.83, 38.45),
                    vector3(2559.92, 4364.94, 38.98),
                    vector3(2565.18, 4359.70, 39.61),
                    vector3(2571.01, 4353.95, 39.90),
                    vector3(2568.83, 4347.27, 39.69),
                    vector3(2566.26, 4349.89, 39.64),
                    vector3(2560.37, 4355.15, 39.49),
                    vector3(2552.77, 4362.26, 38.91),
                    vector3(2547.89, 4366.97, 38.73),
                    vector3(2542.25, 4372.39, 38.39),
                    vector3(2537.36, 4377.13, 37.98),
                    vector3(2532.31, 4382.04, 37.66),
                    vector3(2525.39, 4388.75, 37.11),
                }
            },
            [3] = {
                name = "Grapeseed Field 3",
                center = vector3(2640.0, 4715.0, 34.0),
                radius = 80.0,
                checkpoints = {
                    vector3(2622.21, 4736.86, 33.32),
                    vector3(2624.50, 4734.29, 33.42),
                    vector3(2627.51, 4730.15, 33.65),
                    vector3(2631.60, 4727.32, 33.82),
                    vector3(2635.47, 4722.43, 33.98),
                    vector3(2638.82, 4718.49, 34.12),
                    vector3(2642.03, 4715.29, 34.28),
                    vector3(2645.66, 4711.79, 34.52),
                    vector3(2649.60, 4708.16, 35.06),
                    vector3(2653.39, 4704.69, 35.63),
                    vector3(2657.42, 4700.98, 36.18),
                    vector3(2661.56, 4697.12, 36.69),
                    vector3(2665.56, 4693.60, 37.05),
                    vector3(2659.63, 4687.43, 36.39),
                    vector3(2651.72, 4694.48, 35.31),
                    vector3(2647.67, 4697.65, 34.73),
                    vector3(2643.12, 4701.03, 34.57),
                    vector3(2638.94, 4705.11, 34.37),
                    vector3(2635.19, 4709.35, 34.03),
                    vector3(2631.61, 4713.30, 33.78),
                    vector3(2627.94, 4717.22, 33.88),
                    vector3(2624.69, 4721.40, 33.67),
                    vector3(2621.10, 4724.92, 33.59),
                    vector3(2617.80, 4728.60, 33.49),
                    vector3(2614.75, 4732.21, 33.32),
                }
            },
            [4] = {
                name = "Grapeseed Field 4",
                center = vector3(2320.0, 5135.0, 50.0),
                radius = 80.0,
                checkpoints = {
                    vector3(2346.02, 5117.68, 47.31),
                    vector3(2342.17, 5121.40, 47.25),
                    vector3(2338.48, 5124.99, 47.44),
                    vector3(2334.46, 5128.94, 47.75),
                    vector3(2330.76, 5132.62, 48.16),
                    vector3(2326.80, 5136.52, 48.80),
                    vector3(2322.81, 5140.43, 49.43),
                    vector3(2319.49, 5143.69, 50.18),
                    vector3(2315.49, 5147.57, 51.15),
                    vector3(2311.13, 5151.87, 52.25),
                    vector3(2307.18, 5155.85, 53.37),
                    vector3(2303.32, 5159.71, 54.46),
                    vector3(2299.90, 5163.14, 55.60),
                    vector3(2295.41, 5159.09, 55.00),
                    vector3(2298.55, 5155.70, 53.93),
                    vector3(2302.73, 5151.52, 52.85),
                    vector3(2307.26, 5146.91, 51.69),
                    vector3(2311.74, 5142.56, 50.68),
                    vector3(2315.86, 5138.63, 49.76),
                    vector3(2319.60, 5135.05, 49.06),
                    vector3(2323.96, 5130.84, 48.38),
                    vector3(2328.90, 5126.07, 47.67),
                    vector3(2332.70, 5122.43, 47.35),
                    vector3(2336.74, 5118.55, 46.99),
                    vector3(2341.17, 5114.18, 47.01),
                }
            },
            [5] = {
                name = "Grapeseed Field 5",
                center = vector3(2305.0, 5120.0, 48.0),
                radius = 80.0,
                checkpoints = {
                    vector3(2321.40, 5092.69, 45.64),
                    vector3(2317.98, 5095.91, 45.88),
                    vector3(2314.23, 5099.50, 46.23),
                    vector3(2310.21, 5103.34, 46.65),
                    vector3(2305.81, 5107.48, 47.15),
                    vector3(2301.77, 5111.37, 47.67),
                    vector3(2297.24, 5115.78, 48.26),
                    vector3(2293.16, 5119.64, 48.86),
                    vector3(2288.66, 5123.91, 49.55),
                    vector3(2284.23, 5128.21, 50.29),
                    vector3(2279.43, 5132.73, 51.14),
                    vector3(2274.84, 5137.20, 52.23),
                    vector3(2271.98, 5140.13, 53.01),
                    vector3(2279.41, 5147.36, 53.77),
                    vector3(2282.88, 5144.30, 52.91),
                    vector3(2287.12, 5140.14, 51.91),
                    vector3(2291.86, 5135.56, 50.96),
                    vector3(2296.04, 5131.42, 50.20),
                    vector3(2300.65, 5127.01, 49.45),
                    vector3(2305.34, 5122.21, 48.70),
                    vector3(2309.61, 5117.93, 48.02),
                    vector3(2314.17, 5113.30, 47.29),
                    vector3(2318.80, 5108.66, 46.75),
                    vector3(2323.20, 5104.48, 46.29),
                    vector3(2327.08, 5100.75, 46.06),
                    vector3(2331.47, 5096.38, 45.76),
                    vector3(2335.71, 5100.64, 46.09),
                    vector3(2333.63, 5103.95, 46.28),
                    vector3(2331.00, 5106.68, 46.42),
                    vector3(2327.21, 5110.58, 46.67),
                    vector3(2323.58, 5114.34, 47.03),
                    vector3(2319.56, 5118.21, 47.42),
                    vector3(2315.98, 5121.77, 48.01),
                    vector3(2312.57, 5125.49, 48.58),
                    vector3(2308.78, 5129.17, 49.21),
                    vector3(2304.81, 5132.80, 49.96),
                    vector3(2301.02, 5136.29, 50.68),
                    vector3(2297.21, 5140.24, 51.46),
                    vector3(2293.46, 5143.87, 52.24),
                    vector3(2289.92, 5147.70, 53.05),
                    vector3(2286.15, 5151.25, 54.03),
                    vector3(2282.17, 5155.63, 55.19),
                }
            },
        },

        Livestock = {
            Cows = {
                Model = "a_c_cow",
                BucketModel = "prop_bucket_02a",
                Coords = {
                    vector4(2458.6694, 4779.6597, 34.5319, 313.1285),
                    vector4(2459.8394, 4778.3071, 34.5071, 311.1652),
                    vector4(2461.2627, 4776.6924, 34.4737, 314.5341),
                    vector4(2474.9377, 4763.1787, 34.3038, 312.5450),
                    vector4(2475.9463, 4761.8481, 34.3038, 308.7209),
                    vector4(2477.3916, 4760.3833, 34.3038, 312.0520),
                    vector4(2492.0312, 4763.3525, 34.3550, 40.8756),
                    vector4(2493.1978, 4764.9995, 34.3810, 42.5313),
                    vector4(2494.9497, 4766.7080, 34.4130, 41.5496),
                    vector4(2501.1714, 4752.4907, 34.3038, 132.9270),
                    vector4(2502.8740, 4750.6279, 34.3038, 132.5852),
                },
                RewardItem = "milk_bucket",
                Cooldown = 60000, -- 1 minute cooldown per cow
            },
            Chickens = {
                Model = "a_c_hen",
                Zone = {
                    center = vector3(2379.1633, 5053.2207, 46.4446),
                    radius = 10.0
                },
                MaxChickens = 10,
                CatchChance = 70, -- % chance to catch a chicken per attempt
                RewardItem = "packaged_chicken"
            },
            Delivery = {
                VehicleModel = "bison",
                SpawnCoords = vector4(2419.5437, 4959.9575, 46.1173, 141.2204),
                Destinations = {
                    vector3(1960.7583, 3740.9993, 32.3437), -- Sandy Shores Shop
                    vector3(1698.3973, 4924.3149, 42.0637), -- Grapeseed Shop
                    vector3(1163.4683, -323.8291, 69.2051), -- City Shop
                }
            }
        },
    },

    Garbage = {
        JobEnabled = true,
        MenuCoords = vector3(-322.0927, -1545.8198, 31.0199),

        Ped = {
            enabled = true,
            model = "s_m_y_garbage",
            coords = vector4(-322.0927, -1545.8198, 30.0199, 267.4930),
        },

        Blip = {
            enabled = true,
            sprite = 318,
            color = 3,
            scale = 0.8,
            name = "blip_garbage_job"
        },

        VehicleSpawnCoords = {
            vector4(-324.3401, -1525.2590, 27.5415, 355.3474),
            vector4(-327.7350, -1525.1943, 27.5357, 1.9071),
            vector4(-330.6578, -1525.1814, 27.5361, 2.7670),
            vector4(-333.7375, -1525.1985, 27.5483, 1.3854),
            vector4(-329.4010, -1522.0081, 27.5346, 177.2573),
            vector4(-326.0842, -1521.9973, 27.5385, 180.8124),
            vector4(-322.7535, -1521.8829, 27.5447, 182.4356),
            vector4(-319.5892, -1521.5884, 27.5521, 180.5049),
        },

        -- Collection zones with predefined coordinates
        Zones = {
            [1] = {
                name = "South Los Santos",
                collectionPoints = {
                    vector4(-635.34, -1775.54, 23.03, 355.00),
                    vector4(-633.21, -1778.35, 23.01, 320.00),
                    vector4(-629.86, -1784.26, 23.00, 275.00),
                    vector4(-561.69, -1801.50, 21.65, 135.00),
                    vector4(-561.97, -1798.61, 21.61, 70.00),
                    vector4(-561.06, -1795.52, 21.53, 80.00),
                    vector4(-636.86, -1743.54, 23.16, 245.00),
                    vector4(-635.65, -1741.26, 23.13, 305.00),
                    vector4(-637.34, -1739.13, 23.19, 285.00),
                    vector4(-626.09, -1666.81, 24.98, 255.00),
                    vector4(-635.80, -1647.57, 24.98, 65.00),
                    vector4(-626.53, -1637.23, 24.98, 330.00),
                    vector4(-424.87, -1721.90, 18.23, 210.00),
                    vector4(-427.27, -1721.42, 18.13, 145.00),
                    vector4(-430.84, -1723.75, 17.99, 235.00),
                    vector4(-624.01, -1609.03, 25.90, 180.00),
                    vector4(-613.27, -1608.83, 25.90, 200.00),
                    vector4(-532.10, -1781.66, 20.51, 135.00),
                    vector4(-533.74, -1778.03, 20.45, 140.00),
                    vector4(-537.20, -1775.73, 20.47, 160.00),
                    vector4(-653.76, -1718.64, 23.72, 105.00),
                    vector4(-652.90, -1723.74, 23.67, 105.00),
                    vector4(-647.70, -1710.81, 23.64, 25.00),
                    vector4(-335.53, -986.23, 29.27, 330.00),
                    vector4(-333.24, -986.63, 29.27, 335.00),
                    vector4(-330.60, -987.60, 29.27, 350.00),
                    vector4(-327.69, -988.84, 29.27, 340.00),
                    vector4(1107.04, -792.03, 57.26, 185.00),
                    vector4(1104.46, -791.74, 57.26, 205.00),
                    vector4(1112.05, -791.34, 57.26, 245.00),
                    vector4(80.51, 21.93, 68.07, 240.00),
                    vector4(80.00, 19.41, 68.11, 250.00),
                    vector4(78.94, 17.14, 68.10, 255.00),
                    vector4(77.45, 23.66, 68.11, 315.00),
                    vector4(73.79, 25.50, 68.36, 340.04),
                    vector4(-71.25, 909.15, 234.62, 315.00),
                    vector4(-73.14, 909.34, 234.63, 25.00),
                    vector4(-67.79, 882.09, 234.74, 175.00),
                    vector4(-65.38, 882.23, 234.84, 190.00),
                    vector4(-1597.21, -851.06, 8.96, 230.00),
                    vector4(-1595.40, -849.49, 8.96, 220.00),
                    vector4(-1591.77, -845.56, 8.96, 235.00),
                }
            },
            [2] = {
                name = "Central LS",
                collectionPoints = {
                    vector4(-21.53, -1512.52, 29.45, 79.95),
                    vector4(-20.00, -1514.68, 29.37, 139.97),
                    vector4(-12.93, -1501.85, 29.11, 55.00),
                    vector4(-16.28, -1505.87, 29.18, 55.00),
                    vector4(175.41, -1523.54, 28.14, 310.00),
                    vector4(177.11, -1526.08, 28.14, 320.00),
                    vector4(180.79, -1530.31, 28.14, 295.00),
                    vector4(113.04, -1574.62, 28.60, 130.00),
                    vector4(111.56, -1573.30, 28.60, 145.00),
                    vector4(119.43, -1578.37, 28.60, 180.00),
                    vector4(266.93, -1695.49, 28.22, 230.00),
                    vector4(268.78, -1693.43, 28.25, 230.00),
                    vector4(262.59, -1700.38, 28.19, 220.00),
                    vector4(51.23, -1706.36, 28.32, 330.00),
                    vector4(53.50, -1708.24, 28.34, 310.00),
                    vector4(46.61, -1704.68, 28.30, 15.00),
                    vector4(42.27, -1706.08, 28.30, 35.00),
                    vector4(140.54, -1497.67, 28.14, 145.00),
                    vector4(138.37, -1495.62, 28.14, 135.00),
                    vector4(141.13, -1500.35, 28.14, 60.00),
                    vector4(23.65, -1593.46, 28.28, 155.00),
                    vector4(26.46, -1595.82, 28.29, 140.00),
                }
            },
        },
    },

    Trucks = {
        { -- !!! The first truck on this list will be given to players as default
            model = "mule",
            label = "Mule",
            price = 35000,
            speed = 90,
            capacity = 2000,
            image = "https://docs.fivem.net/vehicles/mule.webp"
        },
        {
            model = "benson",
            label = "Benson",
            price = 45000,
            speed = 110,
            capacity = 2500,
            image = "https://docs.fivem.net/vehicles/benson.webp"
        },
        {
            model = "pounder",
            label = "Pounder",
            price = 65000,
            speed = 100,
            capacity = 4000,
            image = "https://docs.fivem.net/vehicles/pounder.webp"
        },
        {
            model = "hauler",
            label = "Hauler",
            price = 95000,
            speed = 135,
            capacity = 5500,
            image = "https://docs.fivem.net/vehicles/hauler.webp"
        },
        {
            model = "phantom",
            label = "Phantom",
            price = 85000,
            speed = 140,
            capacity = 5000,
            image = "https://docs.fivem.net/vehicles/phantom.webp"
        },
    }
}