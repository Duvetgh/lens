import Foundation

enum SignalType: String, Sendable {
    case strongBuy = "强烈买入"
    case buy = "买入"
    case hold = "观望"
    case sell = "卖出"
    case strongSell = "强烈卖出"

    var score: Double {
        switch self {
        case .strongBuy: return 1.0
        case .buy: return 0.6
        case .hold: return 0.0
        case .sell: return -0.6
        case .strongSell: return -1.0
        }
    }

    var colorName: String {
        switch self {
        case .strongBuy, .buy: return "bullish"
        case .hold: return "neutral"
        case .sell, .strongSell: return "bearish"
        }
    }

    var emoji: String {
        switch self {
        case .strongBuy: return "🚀"
        case .buy: return "📈"
        case .hold: return "⏸️"
        case .sell: return "📉"
        case .strongSell: return "⚠️"
        }
    }
}

struct IndicatorState: Sendable {
    let name: String
    let value: Double
    let interpretation: String
    let isBullish: Bool?
}

struct TradingSignal: Sendable {
    let type: SignalType
    let confidence: Double
    let score: Double
    let reasons: [String]
    let indicators: [IndicatorState]
    let generatedAt: Date

    var confidencePercent: Int {
        Int(confidence * 100)
    }
}
