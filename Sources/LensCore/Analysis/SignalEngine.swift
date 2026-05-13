import Foundation

struct SignalEngine {

    // Weights must sum to 1.0
    private static let weightRSI = 0.30
    private static let weightMACD = 0.30
    private static let weightMATrend = 0.25
    private static let weightPriceVsMA = 0.15

    static func analyze(ohlc: [OHLCData], currentPrice: Double? = nil) -> TradingSignal? {
        guard ohlc.count >= 30 else { return nil }

        let closes = ohlc.closePrices
        let price = currentPrice ?? closes.last ?? 0

        var weightedScore = 0.0
        var reasons: [String] = []
        var indicators: [IndicatorState] = []

        // RSI
        if let rsi = ohlc.latestRSI() {
            let (rsiScore, rsiReason, rsiState) = evaluateRSI(rsi)
            weightedScore += rsiScore * weightRSI
            if let r = rsiReason { reasons.append(r) }
            indicators.append(rsiState)
        }

        // MACD
        if let macdResult = ohlc.latestMACD(), let histogram = macdResult.histogram.last {
            let prevHist = macdResult.histogram.dropLast().last ?? 0
            let (macdScore, macdReason, macdState) = evaluateMACD(histogram: histogram, prevHistogram: prevHist)
            weightedScore += macdScore * weightMACD
            if let r = macdReason { reasons.append(r) }
            indicators.append(macdState)
        }

        // MA50 vs MA200 trend
        if let ma50 = ohlc.latestEMA(period: 50), let ma200 = ohlc.latestSMA(period: 200) {
            let (maScore, maReason, maState) = evaluateMATrend(ma50: ma50, ma200: ma200)
            weightedScore += maScore * weightMATrend
            if let r = maReason { reasons.append(r) }
            indicators.append(maState)
        } else if let ma20 = ohlc.latestEMA(period: 20), let ma50 = ohlc.latestEMA(period: 50) {
            let (maScore, maReason, maState) = evaluateMATrend(ma50: ma20, ma200: ma50)
            weightedScore += maScore * weightMATrend
            if let r = maReason { reasons.append(r) }
            indicators.append(maState)
        }

        // Price vs MA20
        if let ma20 = ohlc.latestEMA(period: 20) {
            let (pvScore, pvReason, pvState) = evaluatePriceVsMA(price: price, ma: ma20)
            weightedScore += pvScore * weightPriceVsMA
            if let r = pvReason { reasons.append(r) }
            indicators.append(pvState)
        }

        let signalType = signalTypeFromScore(weightedScore)
        let confidence = min(abs(weightedScore), 1.0)

        return TradingSignal(
            type: signalType,
            confidence: confidence,
            score: weightedScore,
            reasons: reasons,
            indicators: indicators,
            generatedAt: Date()
        )
    }

    // MARK: - Individual evaluators

    private static func evaluateRSI(_ rsi: Double) -> (Double, String?, IndicatorState) {
        let score: Double
        let reason: String?
        let isBullish: Bool?

        switch rsi {
        case ..<25:
            score = 1.0; reason = "RSI \(String(format: "%.1f", rsi)) 极度超卖，强烈反弹信号"; isBullish = true
        case 25..<35:
            score = 0.6; reason = "RSI \(String(format: "%.1f", rsi)) 处于超卖区间"; isBullish = true
        case 35..<45:
            score = 0.2; reason = nil; isBullish = nil
        case 45..<55:
            score = 0.0; reason = nil; isBullish = nil
        case 55..<65:
            score = -0.2; reason = nil; isBullish = nil
        case 65..<75:
            score = -0.6; reason = "RSI \(String(format: "%.1f", rsi)) 进入超买区间"; isBullish = false
        default:
            score = -1.0; reason = "RSI \(String(format: "%.1f", rsi)) 极度超买，回调风险高"; isBullish = false
        }

        let state = IndicatorState(
            name: "RSI(14)",
            value: rsi,
            interpretation: rsiInterpretation(rsi),
            isBullish: isBullish
        )
        return (score, reason, state)
    }

    private static func evaluateMACD(histogram: Double, prevHistogram: Double) -> (Double, String?, IndicatorState) {
        let score: Double
        let reason: String?
        let isBullish: Bool?

        if histogram > 0 && prevHistogram <= 0 {
            score = 1.0; reason = "MACD 柱状图金叉，动能转为向上"; isBullish = true
        } else if histogram < 0 && prevHistogram >= 0 {
            score = -1.0; reason = "MACD 柱状图死叉，动能转为向下"; isBullish = false
        } else if histogram > 0 {
            score = 0.4; reason = nil; isBullish = true
        } else {
            score = -0.4; reason = nil; isBullish = false
        }

        let state = IndicatorState(
            name: "MACD 柱",
            value: histogram,
            interpretation: histogram > 0 ? "多头动能" : "空头动能",
            isBullish: isBullish
        )
        return (score, reason, state)
    }

    private static func evaluateMATrend(ma50: Double, ma200: Double) -> (Double, String?, IndicatorState) {
        let pctDiff = (ma50 - ma200) / ma200 * 100
        let score: Double
        let reason: String?

        if pctDiff > 2 {
            score = 1.0; reason = "短期均线明显高于长期均线，上升趋势确立"
        } else if pctDiff > 0 {
            score = 0.4; reason = nil
        } else if pctDiff < -2 {
            score = -1.0; reason = "短期均线明显低于长期均线，下降趋势确立"
        } else {
            score = -0.4; reason = nil
        }

        let isBullish: Bool? = pctDiff > 0 ? true : (pctDiff < 0 ? false : nil)
        let state = IndicatorState(
            name: "均线趋势",
            value: pctDiff,
            interpretation: String(format: "短均 %.0f%%于长均", pctDiff),
            isBullish: isBullish
        )
        return (score, reason, state)
    }

    private static func evaluatePriceVsMA(price: Double, ma: Double) -> (Double, String?, IndicatorState) {
        let pctAbove = (price - ma) / ma * 100
        let score: Double
        let reason: String?

        if pctAbove > 5 {
            score = -0.5; reason = "价格大幅偏离均线，注意回调风险"
        } else if pctAbove > 0 {
            score = 0.5; reason = nil
        } else if pctAbove < -5 {
            score = 0.5; reason = "价格大幅低于均线，存在均值回归机会"
        } else {
            score = -0.5; reason = nil
        }

        let isBullish: Bool? = pctAbove > 0 ? true : (pctAbove < 0 ? false : nil)
        let state = IndicatorState(
            name: "价格/MA20",
            value: pctAbove,
            interpretation: String(format: "价格%@均线 %.1f%%", pctAbove >= 0 ? "高于" : "低于", abs(pctAbove)),
            isBullish: isBullish
        )
        return (score, reason, state)
    }

    // MARK: - Score → SignalType
    private static func signalTypeFromScore(_ score: Double) -> SignalType {
        switch score {
        case 0.65...: return .strongBuy
        case 0.3..<0.65: return .buy
        case -0.3..<0.3: return .hold
        case -0.65..<(-0.3): return .sell
        default: return .strongSell
        }
    }

    private static func rsiInterpretation(_ rsi: Double) -> String {
        switch rsi {
        case ..<30: return "超卖"
        case 30..<50: return "偏弱"
        case 50..<70: return "偏强"
        default: return "超买"
        }
    }
}
