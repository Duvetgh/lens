import Foundation

enum TechnicalIndicators {

    // MARK: - Simple Moving Average
    static func sma(prices: [Double], period: Int) -> [Double] {
        guard prices.count >= period else { return [] }
        return (period...prices.count).map { i in
            prices[(i - period)..<i].reduce(0, +) / Double(period)
        }
    }

    // MARK: - Exponential Moving Average
    static func ema(prices: [Double], period: Int) -> [Double] {
        guard prices.count >= period else { return [] }
        let k = 2.0 / Double(period + 1)
        var result: [Double] = []
        let firstSMA = prices[0..<period].reduce(0, +) / Double(period)
        result.append(firstSMA)
        for i in period..<prices.count {
            let emaVal = prices[i] * k + result[result.count - 1] * (1 - k)
            result.append(emaVal)
        }
        return result
    }

    // MARK: - RSI (Wilder's smoothing)
    static func rsi(prices: [Double], period: Int = 14) -> [Double] {
        guard prices.count > period else { return [] }
        var gains: [Double] = []
        var losses: [Double] = []
        for i in 1..<prices.count {
            let diff = prices[i] - prices[i - 1]
            gains.append(max(diff, 0))
            losses.append(max(-diff, 0))
        }

        var avgGain = gains[0..<period].reduce(0, +) / Double(period)
        var avgLoss = losses[0..<period].reduce(0, +) / Double(period)

        var rsiValues: [Double] = []
        rsiValues.append(rsiFromAvg(avgGain: avgGain, avgLoss: avgLoss))

        for i in period..<gains.count {
            avgGain = (avgGain * Double(period - 1) + gains[i]) / Double(period)
            avgLoss = (avgLoss * Double(period - 1) + losses[i]) / Double(period)
            rsiValues.append(rsiFromAvg(avgGain: avgGain, avgLoss: avgLoss))
        }
        return rsiValues
    }

    private static func rsiFromAvg(avgGain: Double, avgLoss: Double) -> Double {
        guard avgLoss != 0 else { return 100 }
        let rs = avgGain / avgLoss
        return 100 - (100 / (1 + rs))
    }

    // MARK: - MACD
    struct MACDResult {
        let macdLine: [Double]
        let signalLine: [Double]
        let histogram: [Double]
    }

    static func macd(prices: [Double], fast: Int = 12, slow: Int = 26, signal: Int = 9) -> MACDResult? {
        guard prices.count >= slow + signal else { return nil }
        let fastEMA = ema(prices: prices, period: fast)
        let slowEMA = ema(prices: prices, period: slow)

        let offset = slow - fast
        guard fastEMA.count > offset else { return nil }
        let macdLine = zip(fastEMA.dropFirst(offset), slowEMA).map { $0 - $1 }
        guard macdLine.count >= signal else { return nil }
        let signalLine = ema(prices: macdLine, period: signal)
        let histOffset = macdLine.count - signalLine.count
        let histogram = zip(macdLine.dropFirst(histOffset), signalLine).map { $0 - $1 }

        return MACDResult(macdLine: macdLine, signalLine: signalLine, histogram: histogram)
    }
}

// MARK: - Convenience on arrays of OHLCData
extension Array where Element == OHLCData {
    var closePrices: [Double] { map(\.close) }

    func latestRSI(period: Int = 14) -> Double? {
        TechnicalIndicators.rsi(prices: closePrices, period: period).last
    }

    func latestMACD() -> TechnicalIndicators.MACDResult? {
        TechnicalIndicators.macd(prices: closePrices)
    }

    func latestSMA(period: Int) -> Double? {
        TechnicalIndicators.sma(prices: closePrices, period: period).last
    }

    func latestEMA(period: Int) -> Double? {
        TechnicalIndicators.ema(prices: closePrices, period: period).last
    }

    func smaValues(period: Int) -> [Double] {
        TechnicalIndicators.sma(prices: closePrices, period: period)
    }

    func emaValues(period: Int) -> [Double] {
        TechnicalIndicators.ema(prices: closePrices, period: period)
    }
}
