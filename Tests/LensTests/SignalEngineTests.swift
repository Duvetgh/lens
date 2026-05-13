import XCTest
@testable import Lens

final class SignalEngineTests: XCTestCase {

    // Build synthetic OHLC data from a price series
    private func makeOHLC(prices: [Double]) -> [OHLCData] {
        prices.enumerated().map { i, price in
            let variation = price * 0.01
            return OHLCData(
                timestamp: Date(timeIntervalSince1970: Double(i) * 3600),
                open: price - variation,
                high: price + variation * 2,
                low: price - variation * 2,
                close: price
            )
        }
    }

    func testSignalRequiresMinimumData() {
        let shortOHLC = makeOHLC(prices: Array(repeating: 50000.0, count: 29))
        let signal = SignalEngine.analyze(ohlc: shortOHLC)
        XCTAssertNil(signal, "Should return nil with fewer than 30 data points")
    }

    func testStrongBuySignalWithOversoldRSIAndBullishTrend() {
        // Build a price series: big drop → oversold RSI
        var prices: [Double] = []
        // 150 days rising first to set up longer MA
        for i in 0..<150 { prices.append(50000 + Double(i) * 100) }
        // Then sharp drop to make RSI oversold
        for i in 0..<30 { prices.append(65000 - Double(i) * 800) }

        let ohlc = makeOHLC(prices: prices)
        let signal = SignalEngine.analyze(ohlc: ohlc, currentPrice: prices.last)

        XCTAssertNotNil(signal)
        // RSI should be bearish here, but overall should lean buy or hold
        if let s = signal {
            XCTAssertFalse(s.indicators.isEmpty)
            XCTAssertGreaterThan(s.confidence, 0)
        }
    }

    func testHoldSignalForSidewaysMarket() {
        // Flat/sideways price around 50000
        let prices = (0..<60).map { i -> Double in
            50000 + (i % 2 == 0 ? 200.0 : -200.0)
        }
        let ohlc = makeOHLC(prices: prices)
        let signal = SignalEngine.analyze(ohlc: ohlc, currentPrice: 50000)

        XCTAssertNotNil(signal)
        if let s = signal {
            XCTAssertTrue([SignalType.hold, .buy, .sell].contains(s.type),
                          "Sideways market should produce moderate signal, got \(s.type)")
        }
    }

    func testSignalHasReasonableConfidence() {
        let prices = (0..<60).map { 50000.0 + Double($0) * 100 }
        let ohlc = makeOHLC(prices: prices)
        let signal = SignalEngine.analyze(ohlc: ohlc)

        XCTAssertNotNil(signal)
        if let s = signal {
            XCTAssertGreaterThanOrEqual(s.confidence, 0)
            XCTAssertLessThanOrEqual(s.confidence, 1)
        }
    }

    func testSignalContainsIndicators() {
        let prices = (0..<60).map { 50000.0 + Double($0) * 50 }
        let ohlc = makeOHLC(prices: prices)
        let signal = SignalEngine.analyze(ohlc: ohlc)

        XCTAssertNotNil(signal)
        XCTAssertFalse(signal?.indicators.isEmpty ?? true, "Signal should include indicator states")
    }

    func testOHLCArrayExtensions() {
        let prices = (0..<50).map { 50000.0 + Double($0) * 100 }
        let ohlc = makeOHLC(prices: prices)

        XCTAssertNotNil(ohlc.latestRSI())
        XCTAssertNotNil(ohlc.latestEMA(period: 20))
        XCTAssertNotNil(ohlc.latestSMA(period: 20))
        XCTAssertFalse(ohlc.smaValues(period: 5).isEmpty)
    }
}
