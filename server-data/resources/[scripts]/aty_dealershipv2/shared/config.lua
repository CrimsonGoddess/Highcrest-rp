Config = {
    Target = true, 
    RealisticOrder = true,
    OrderCooldown = 1, -- Minute
    OrderPickupLocation = {
        vector4(1204.3624, -3099.4116, 5.8572, 0.0),
        vector4(1189.3235, -3099.0823, 5.8527, 359.4113),
        vector4(1219.5840, -3211.6548, 5.8247, 176.5703),
        vector4(1234.6885, -3211.9800, 5.8174, 181.4109)
    }, -- Multiple pickup points for orders
    OrderTruckModel = "phantom", -- Truck model to spawn
    OrderTrailerModel = "tr4", -- Trailer model to spawn
    DefaultStock = 1,
    MaxListings = 5,
    MaxCartItems = 5, -- Maximum total vehicle count in a single cart order (e.g. 2 Adder + 3 T20 = 5)
    TestTime = 60, -- 1 minute
    
    -- Payment Interval (Hours)
    -- 12 = 12 Hours
    -- 24 = Daily
    -- 168 = Weekly
    -- 720 = Monthly
    PaymentInterval = 24, -- Default: 24 Hours
    MaxInstallmentMonths = 24, -- Maximum months for installments
    MaxActiveInstallments = 3, -- Maximum number of active installments a player can have

    -- Finance Settings
    FinanceInterest = 0.05, -- 5% base interest for taking installments
    FinanceLateFee = 0.02, -- 2% fee added every interval if overdue
    FinanceCheckFullPrice = true, -- If true, player must have the FULL price in bank to use finance
    FinanceFirstPaymentRequired = true, -- If true, first payment is deducted immediately on purchase

    -- UI Settings
    LoadingTimeout = 2000, -- 2 seconds timeout for vehicle loading in UI

    CommandSuggestion = "Dealership Menu",
    Commands = {
        Admin = "dealershipadmin",
        DirectSale = "directsale",
        Installments = "installments",
    },
    AdminPermissions = {
        "god",
        "admin",
        "superadmin"
    },

    -- Deprecated --
    Admins = {
        -- 'license:d208ecb571b4329d88941147ae4bb045193b7104'
    },
    -- Deprecated --

    UI = {
        -- Primary theme color (main accent color)
        PrimaryColor = "#69ffec",
        PrimaryColorDark = "#3f998e",
        
        -- Background colors
        BackgroundPrimary = "#0c0e12",
        BackgroundSecondary = "#2c2f3a",
        
        -- Text colors
        TextPrimary = "#ffffff",
        TextSecondary = "#999999",
        
        -- Button gradients
        ButtonPrimaryStart = "#69ffec",
        ButtonPrimaryEnd = "#3f998e",
        ButtonSecondaryStart = "#ffffff",
        ButtonSecondaryEnd = "#999999",
        
        -- Status colors
        StatusSuccess = "#1f8a43",
        StatusWarning = "#d78024",
        StatusError = "#eb3333",
        StatusDanger = "#d03737",
    },

    -- Default Settings
    Defaults = {
        PedModel = "ig_siemonyetarian",
        DefaultStock = 5,
    },

    -- Interaction Settings
    Interactions = {
        ZoneRadius = 4.0,
        ZoneDistance = 4.0,
        ManageRadius = 2.0,
        ManageDistance = 2.0,
        PurchaseRadius = 2.0,
        PurchaseDistance = 2.0,
        ShowcaseRadius = 2.0,
        ShowcaseDistance = 2.0,
    },

    -- Blip Settings
    Blips = {
        OrderTruck = { Sprite = 477, Color = 5 },
        OrderPickup = { Sprite = 479, Color = 5 },
        OrderDelivery = { Sprite = 478, Color = 1 },
    },

    -- Marker Settings
    Markers = {
        Order = { Type = 2, Color = { r = 255, g = 255, b = 255, a = 255 }, Scale = 1.5 },
        General = { Type = 1, Color = { r = 255, g = 255, b = 255, a = 100 }, Scale = 1.0 },
        LocationSelector = { Type = 1, Color = { r = 100, g = 255, b = 100, a = 100 }, Scale = 1.0 },
    },

    -- Camera Settings
    Camera = {
        Offset = vector3(3.5, 7.0, 0.5), -- Camera offset from vehicle/preview
        ZOffset = 1.5,
        PointZOffset = 0.5,
        FOV = 50.0,
        MaxZoom = 50.0,
    },

    -- Preview Settings
    Preview = {
        PrimaryColor = { r = 0, g = 0, b = 0 },
        SecondaryColor = { r = 255, g = 255, b = 255 },
        Plate = "PREVIEW",
        LoaderDelay = 100,
    },

    -- Test Drive Settings
    TestDrive = {
        TextPosition = { x = 0.5, y = 0.95 },
        TextStyle = { Scale = 0.3, Color = { r = 255, g = 255, b = 255, a = 255 } },
        FadeTime = 250,
    },

    -- Vehicle Performance Stat Settings
    VehicleStats = {
        Icons = {
            Speed = "speed",
            Acceleration = "acceleration",
            Braking = "braking",
            Traction = "traction",
            Seats = "fas fa-users",
            Drivetrain = "fas fa-right-left"
        },
        AWD_Threshold = 0.3,
        Normalization = { -- [min, max] for calculating percentage for UI
            Speed = { 100, 180 },
            Acceleration = { 0.1, 0.4 },
            Handling = { 20, 45 },
            Braking = { 0.0, 1.0 },
            Traction = { 1, 3 }
        }
    },

    -- Limits and Constraints
    Limits = {
        Money = 999999999,
        ListingDistance = 30.0,
    },

    -- Purchased Vehicle Settings
    PurchasedVehicle = {
        Fuel = 100.0,
    },

    OnVehiclePurchase = function(source, model, plate, price, method)
        -- This function runs on the server when a vehicle is purchased.
        -- source: Player server ID
        -- model: Vehicle model name
        -- plate: Vehicle license plate
        -- price: Final purchase price
        -- method: Payment method ('cash', 'bank', 'finance')
        
        print(string.format("^2[aty_dealershipv2]^7 Player %s purchased %s with plate %s for $%s via %s", source, model, plate, price, method))
    end,

    -- Default Ranks & Permissions
    DefaultRanks = {
        ["boss"] = {
            label = "Boss",
            canWithdraw = true,
            canDeposit = true,
            canOrder = true,
            canDirectSale = true,
            canManageEmployees = true,
            canEditRanks = true,
            canEditPrices = true,
            canManageStock = true,
            canCreateCoupons = true,
            canCreateListing = true
        },
        ["manager"] = {
            label = "Manager",
            canWithdraw = false,
            canDeposit = true,
            canOrder = true,
            canDirectSale = true,
            canManageEmployees = true,
            canEditRanks = false,
            canEditPrices = true,
            canManageStock = true,
            canCreateCoupons = true,
            canCreateListing = true
        },
        ["employee"] = {
            label = "Employee",
            canWithdraw = false,
            canDeposit = false,
            canOrder = false,
            canDirectSale = true,
            canManageEmployees = false,
            canEditRanks = false,
            canEditPrices = false,
            canManageStock = false,
            canCreateCoupons = false,
            canCreateListing = false
        }
    }
}