-- Server-only settings. Never sent to clients.
ServerConfig = {}

ServerConfig.Webhooks = { purchase = '', quote = '', repair = '', security = '', admin = '' }
ServerConfig.WebhookName = 'aty_mechanic'

-- Optional hooks, each called inside pcall.
ServerConfig.Hooks = {
    canOpen         = nil, -- function(src, shopId, plate) -> boolean, reasonKey
    vehicleValue    = nil, -- function(modelHash, modelName) -> int|nil
    priceModifier   = nil, -- function(src, shopId, catId, optionId, price) -> int (can only lower the price)
    onPurchase      = nil, -- function(event)
    onQuoteAccepted = nil, -- function(event)
    onWorkOrderClosed = nil, -- function(event) { ref, status, paid, refund, commission, plate, ... }
    getMileage      = nil, -- function(plate) -> meters  (Config.Mileage.provider = 'hook')
}
