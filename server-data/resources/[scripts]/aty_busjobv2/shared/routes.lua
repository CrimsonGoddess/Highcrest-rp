Routes = {
    ["route_one"] = {
        name = "route_one",
        routeName = "Beach Route",
        time = "12:00", -- Estimated time
        price = 13,-- Ticket price
        salary =  100, -- Salary for the driver
        minRoutes = 0, -- Minimum number of routes to start
        image = "default.png",
        exp = 20, -- Experience for the driver

        Stops = {
            [1] = {
                StopName = "Garage Stop",
                Coords = vector4(443.1071, -668.5023, 28.6793, 181.4698),
                MarkerCoords = vector4(442.6248, -673.2114, 28.6286, 89.7514),
                Passengers = math.random(1, 4) -- Random number of passengers between 1 and 5, going more than 5 will cause the npc's to glitch out
            },
            [2] = {
                StopName = "Hospital Stop",
                Coords = vector4(304.6888, -765.4173, 29.3097, 249.4720),
                MarkerCoords = vector4(307.5790, -766.6697, 29.2618, 160.0370),
                Passengers = math.random(1, 4)
            },
            [3] = {
                StopName = "Bank Stop",
                Coords = vector4(115.1974, -782.2239, 31.4007, 158.4597),
                MarkerCoords = vector4(113.4608, -785.9155, 31.4043, 68.7708),
                Passengers = math.random(1, 4)
            },
            [4] = {
                StopName = "Snr. Buns Stop",
                Coords = vector4(-466.7070, -644.5952, 32.3900, 180.2607),
                MarkerCoords = vector4(-466.5188, -649.0596, 32.3073, 177.3937),
                Passengers = math.random(1, 4)
            },
            [5] = {
                StopName = "Coffee Shop Stop",
                Coords = vector4(-859.4801, -596.0468, 29.0661, 115.7758),
                MarkerCoords = vector4(-863.5064, -598.4412, 29.0124, 115.0676),
                Passengers = math.random(1, 4)
            },
            [6] = {
                StopName = "Life Invader Stop",
                Coords = vector4(-1022.5198, -290.0510, 37.8526, 121.8971),
                MarkerCoords = vector4(-1027.5537, -292.2054, 37.7824, 63.7198),
                Passengers = math.random(1, 4)
            },
            [7] = {
                StopName = "Wigwam Burger Stop",
                Coords = vector4(-1527.2899, -464.9218, 35.4041, 210.8542),
                MarkerCoords = vector4(-1526.2609, -467.3112, 35.3289, 207.4625),
                Passengers = math.random(1, 4)
            },
            [8] = {
                StopName = "Luxury Houses Stop",
                Coords = vector4(-1824.6697, -421.7312, 43.9579, 135.6586),
                MarkerCoords = vector4(-1827.8352, -425.0514, 43.8543, 136.7378),
                Passengers = math.random(1, 4)
            },
            [9] = {
                StopName = "Kortz Center Stop",
                Coords = vector4(-2035.0762, -158.7680, 26.9367, 195.0774),
                MarkerCoords = vector4(-2034.4767, -161.3965, 26.6891, 10.6060),
                Passengers = math.random(1, 4)
            },
            [10] = {
                StopName = "Under Of Beach Bridge Stop",
                Coords = vector4(-1540.1799, -863.0820, 10.1731, 337.1793),
                MarkerCoords = vector4(-1538.7463, -859.6249, 10.0753, 330.9550),
                Passengers = math.random(1, 4)
            },
            [11] = {
                StopName = "Vespucci Beach Stop",
                Coords = vector4(-1457.4222, -969.7784, 7.1916, 317.0750),
                MarkerCoords = vector4(-1454.3167, -958.8276, 7.3291, 65.2076),
                Passengers = math.random(1, 4)
            },
            [12] = {
                StopName = "Vespucci Maze Bank",
                Coords = vector4(-1347.9673, -864.4904, 16.6516, 46.4552),
                MarkerCoords = vector4(-1350.6779, -861.9150, 16.5118, 46.2242),
                Passengers = math.random(1, 4)
            },
            [13] = {
                StopName = "Astro Theaters",
                Coords = vector4(-1354.5328, -698.5544, 25.1641, 37.0878),
                MarkerCoords = vector4(-1356.7698, -695.4366, 25.0142, 34.0163),
                Passengers = math.random(1, 4)
            },
            [14] = {
                StopName = "Vespucci Mall Center",
                Coords = vector4(-1325.5914, -377.2143, 36.7214, 24.1566),
                MarkerCoords = vector4(-1327.2625, -373.4975, 36.5941, 24.6273),
                Passengers = math.random(1, 4)
            },
            [15] = {
                StopName = "Life Invader Office",
                Coords = vector4(-1041.5416, -214.7287, 37.8219, 22.6654),
                MarkerCoords = vector4(-1044.1183, -210.7077, 37.6838, 32.8536),
                Passengers = math.random(1, 4)
            },
            [16] = {
                StopName = "Mount Zonah Medical Center",
                Coords = vector4(-548.6861, -387.7703, 35.1284, 0.6951),
                MarkerCoords = vector4(-548.7363, -384.1327, 35.0237, 194.3282),
                Passengers = math.random(1, 4)
            },
            [17] = {
                StopName = "Arcadius Business Center",
                Coords = vector4(-254.9769, -600.3829, 33.8689, 246.9425),
                MarkerCoords = vector4(-251.4514, -601.8483, 33.7706, 248.0152),
                Passengers = math.random(1, 4)
            },
            [18] = {
                StopName = "Last Stop",
                Coords = vector4(223.3740, -858.2401, 30.1451, 336.9944),
                MarkerCoords = vector4(224.7674, -854.7672, 29.9974, 341.0855),
                Passengers = math.random(1, 4)
            }
        }
    },
    ["route_two"] = {
        name = "route_two",
        routeName = "Beach Route",
        time = "12:00", -- Estimated time
        price = 13,-- Ticket price
        salary =  100, -- Salary for the driver
        minRoutes = 5, -- Minimum number of routes to start
        image = "default.png",
        exp = 20, -- Experience for the driver

        Stops = {
            [1] = {
                StopName = "Vespucci Beach 1",
                Coords = vector4(443.1071, -668.5023, 28.6793, 181.4698),
                MarkerCoords = vector4(443.1071, -668.5023, 28.6793, 181.4698),
                Passengers = math.random(1, 5)
            },
            [2] = {
                StopName = "Vespucci Beach 2",
                Coords = vector4(304.6888, -765.4173, 29.3097, 249.4720),
                MarkerCoords = vector4(304.6888, -765.4173, 29.3097, 249.4720),
                Passengers = math.random(1, 5)
            },
            [3] = {
                StopName = "Vespucci Beach 3",
                Coords = vector4(115.1974, -782.2239, 31.4007, 158.4597),
                MarkerCoords = vector4(115.1974, -782.2239, 31.4007, 158.4597),
                Passengers = math.random(1, 5)
            },
            -- [4] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-466.7070, -644.5952, 32.3900, 180.2607),
            --     MarkerCoords = vector4(-466.7070, -644.5952, 32.3900, 180.2607),
            --     Passengers = math.random(1, 5)
            -- },
            -- [5] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-859.4801, -596.0468, 29.0661, 115.7758),
            --     MarkerCoords = vector4(-859.4801, -596.0468, 29.0661, 115.7758),
            --     Passengers = math.random(1, 5)
            -- },
            -- [6] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-1022.5198, -290.0510, 37.8526, 121.8971),
            --     MarkerCoords = vector4(-1022.5198, -290.0510, 37.8526, 121.8971),
            --     Passengers = math.random(1, 5)
            -- },
            -- [7] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-1527.2899, -464.9218, 35.4041, 210.8542),
            --     MarkerCoords = vector4(-1527.2899, -464.9218, 35.4041, 210.8542),
            --     Passengers = math.random(1, 5)
            -- },
            -- [8] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-1824.6697, -421.7312, 43.9579, 135.6586),
            --     MarkerCoords = vector4(-1824.6697, -421.7312, 43.9579, 135.6586),
            --     Passengers = math.random(1, 5)
            -- },
            -- [9] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-2046.4653, -427.5681, 11.4479, 323.9531),
            --     MarkerCoords = vector4(-2046.4653, -427.5681, 11.4479, 323.9531),
            --     Passengers = math.random(1, 5)
            -- },
            -- [10] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-1540.1799, -863.0820, 10.1731, 337.1793),
            --     MarkerCoords = vector4(-1540.1799, -863.0820, 10.1731, 337.1793),
            --     Passengers = math.random(1, 5)
            -- },
            -- [11] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-1457.4222, -969.7784, 7.1916, 317.0750),
            --     MarkerCoords = vector4(-1457.4222, -969.7784, 7.1916, 317.0750),
            --     Passengers = math.random(1, 5)
            -- },
        }
    },
    ["route_three"] = {
        name = "route_three",
        routeName = "Beach Route",
        time = "12:00", -- Estimated time
        price = 13,-- Ticket price
        salary =  100, -- Salary for the driver
        minRoutes = 10, -- Minimum number of routes to start
        image = "default.png",
        exp = 20, -- Experience for the driver

        Stops = {
            [1] = {
                StopName = "Vespucci Beach 1",
                Coords = vector4(443.1071, -668.5023, 28.6793, 181.4698),
                MarkerCoords = vector4(443.1071, -668.5023, 28.6793, 181.4698),
                Passengers = math.random(3, 6)
            },
            [2] = {
                StopName = "Vespucci Beach 2",
                Coords = vector4(304.6888, -765.4173, 29.3097, 249.4720),
                MarkerCoords = vector4(304.6888, -765.4173, 29.3097, 249.4720),
                Passengers = math.random(3, 7)
            },
            [3] = {
                StopName = "Vespucci Beach 3",
                Coords = vector4(115.1974, -782.2239, 31.4007, 158.4597),
                MarkerCoords = vector4(115.1974, -782.2239, 31.4007, 158.4597),
                Passengers = math.random(3, 8)
            },
            -- [4] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-466.7070, -644.5952, 32.3900, 180.2607),
            --     MarkerCoords = vector4(-466.7070, -644.5952, 32.3900, 180.2607),
            --     Passengers = math.random(1, 5)
            -- },
            -- [5] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-859.4801, -596.0468, 29.0661, 115.7758),
            --     MarkerCoords = vector4(-859.4801, -596.0468, 29.0661, 115.7758),
            --     Passengers = math.random(1, 5)
            -- },
            -- [6] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-1022.5198, -290.0510, 37.8526, 121.8971),
            --     MarkerCoords = vector4(-1022.5198, -290.0510, 37.8526, 121.8971),
            --     Passengers = math.random(1, 5)
            -- },
            -- [7] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-1527.2899, -464.9218, 35.4041, 210.8542),
            --     MarkerCoords = vector4(-1527.2899, -464.9218, 35.4041, 210.8542),
            --     Passengers = math.random(1, 5)
            -- },
            -- [8] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-1824.6697, -421.7312, 43.9579, 135.6586),
            --     MarkerCoords = vector4(-1824.6697, -421.7312, 43.9579, 135.6586),
            --     Passengers = math.random(1, 5)
            -- },
            -- [9] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-2046.4653, -427.5681, 11.4479, 323.9531),
            --     MarkerCoords = vector4(-2046.4653, -427.5681, 11.4479, 323.9531),
            --     Passengers = math.random(1, 5)
            -- },
            -- [10] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-1540.1799, -863.0820, 10.1731, 337.1793),
            --     MarkerCoords = vector4(-1540.1799, -863.0820, 10.1731, 337.1793),
            --     Passengers = math.random(1, 5)
            -- },
            -- [11] = {
            --     StopName = "Vespucci Beach",
            --     Coords = vector4(-1457.4222, -969.7784, 7.1916, 317.0750),
            --     MarkerCoords = vector4(-1457.4222, -969.7784, 7.1916, 317.0750),
            --     Passengers = math.random(1, 5)
            -- },
        }
    },
}