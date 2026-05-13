import Foundation

struct BTCTicker: Sendable {
    let price: Double
    let priceChange24h: Double
    let priceChangePercent24h: Double
    let high24h: Double
    let low24h: Double
    let volume24h: Double
    let quoteVolume24h: Double
    let timestamp: Date

    var formattedPrice: String {
        price.formatted(.currency(code: "USD"))
    }

    var isPositive: Bool {
        priceChangePercent24h >= 0
    }
}

extension BTCTicker {
    init?(binanceJSON: [String: Any]) {
        guard
            let priceStr = binanceJSON["c"] as? String, let price = Double(priceStr),
            let changeStr = binanceJSON["p"] as? String, let change = Double(changeStr),
            let changePctStr = binanceJSON["P"] as? String, let changePct = Double(changePctStr),
            let highStr = binanceJSON["h"] as? String, let high = Double(highStr),
            let lowStr = binanceJSON["l"] as? String, let low = Double(lowStr),
            let volStr = binanceJSON["v"] as? String, let vol = Double(volStr),
            let quoteVolStr = binanceJSON["q"] as? String, let quoteVol = Double(quoteVolStr)
        else { return nil }

        self.price = price
        self.priceChange24h = change
        self.priceChangePercent24h = changePct
        self.high24h = high
        self.low24h = low
        self.volume24h = vol
        self.quoteVolume24h = quoteVol
        self.timestamp = Date()
    }
}
