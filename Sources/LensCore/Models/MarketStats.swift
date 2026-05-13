import Foundation

struct MarketStats: Sendable {
    let marketCapUSD: Double
    let totalVolumeUSD: Double
    let circulatingSupply: Double
    let allTimeHigh: Double
    let allTimeHighDate: Date?
    let priceChangePercent7d: Double
    let priceChangePercent30d: Double
    let fetchedAt: Date

    var formattedMarketCap: String {
        formatLargeNumber(marketCapUSD)
    }

    var formattedVolume: String {
        formatLargeNumber(totalVolumeUSD)
    }

    private func formatLargeNumber(_ value: Double) -> String {
        switch value {
        case 1_000_000_000_000...:
            return String(format: "$%.2fT", value / 1_000_000_000_000)
        case 1_000_000_000...:
            return String(format: "$%.2fB", value / 1_000_000_000)
        case 1_000_000...:
            return String(format: "$%.2fM", value / 1_000_000)
        default:
            return value.formatted(.currency(code: "USD"))
        }
    }
}

extension MarketStats {
    init?(coinGeckoJSON: [String: Any]) {
        guard
            let marketData = coinGeckoJSON["market_data"] as? [String: Any],
            let mcDict = marketData["market_cap"] as? [String: Any],
            let mc = mcDict["usd"] as? Double,
            let volDict = marketData["total_volume"] as? [String: Any],
            let vol = volDict["usd"] as? Double,
            let supply = marketData["circulating_supply"] as? Double,
            let athDict = marketData["ath"] as? [String: Any],
            let ath = athDict["usd"] as? Double,
            let pct7dDict = marketData["price_change_percentage_7d_in_currency"] as? [String: Any],
            let pct7d = pct7dDict["usd"] as? Double,
            let pct30dDict = marketData["price_change_percentage_30d_in_currency"] as? [String: Any],
            let pct30d = pct30dDict["usd"] as? Double
        else { return nil }

        self.marketCapUSD = mc
        self.totalVolumeUSD = vol
        self.circulatingSupply = supply
        self.allTimeHigh = ath
        self.priceChangePercent7d = pct7d
        self.priceChangePercent30d = pct30d
        self.fetchedAt = Date()

        if
            let athDateDict = marketData["ath_date"] as? [String: Any],
            let athDateStr = athDateDict["usd"] as? String
        {
            let formatter = ISO8601DateFormatter()
            self.allTimeHighDate = formatter.date(from: athDateStr)
        } else {
            self.allTimeHighDate = nil
        }
    }
}
