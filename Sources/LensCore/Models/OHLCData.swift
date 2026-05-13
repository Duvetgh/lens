import Foundation

struct OHLCData: Identifiable, Sendable {
    let id: UUID
    let timestamp: Date
    let open: Double
    let high: Double
    let low: Double
    let close: Double
    let volume: Double

    init(timestamp: Date, open: Double, high: Double, low: Double, close: Double, volume: Double = 0) {
        self.id = UUID()
        self.timestamp = timestamp
        self.open = open
        self.high = high
        self.low = low
        self.close = close
        self.volume = volume
    }

    var isBullish: Bool { close >= open }
    var bodyRange: Double { abs(close - open) }
    var fullRange: Double { high - low }
}

extension OHLCData {
    static func fromCoinGecko(_ array: [Double]) -> OHLCData? {
        guard array.count >= 5 else { return nil }
        let timestamp = Date(timeIntervalSince1970: array[0] / 1000)
        return OHLCData(timestamp: timestamp, open: array[1], high: array[2], low: array[3], close: array[4])
    }
}

enum Timeframe: String, CaseIterable, Identifiable {
    case day1 = "1D"
    case week1 = "7D"
    case month1 = "30D"

    var id: String { rawValue }

    var coinGeckoDays: Int {
        switch self {
        case .day1: return 1
        case .week1: return 7
        case .month1: return 30
        }
    }
}
