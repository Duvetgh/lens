import XCTest
@testable import Lens

final class TechnicalIndicatorsTests: XCTestCase {

    // MARK: - SMA
    func testSMABasic() {
        let prices = [1.0, 2.0, 3.0, 4.0, 5.0]
        let result = TechnicalIndicators.sma(prices: prices, period: 3)
        XCTAssertEqual(result.count, 3)
        XCTAssertEqual(result[0], 2.0, accuracy: 0.001)
        XCTAssertEqual(result[1], 3.0, accuracy: 0.001)
        XCTAssertEqual(result[2], 4.0, accuracy: 0.001)
    }

    func testSMAInsufficientData() {
        let result = TechnicalIndicators.sma(prices: [1.0, 2.0], period: 3)
        XCTAssertTrue(result.isEmpty)
    }

    // MARK: - EMA
    func testEMAFirstValueEqualsFirstSMA() {
        let prices = [10.0, 11.0, 12.0, 13.0, 14.0]
        let period = 3
        let ema = TechnicalIndicators.ema(prices: prices, period: period)
        let sma = TechnicalIndicators.sma(prices: prices, period: period)
        XCTAssertFalse(ema.isEmpty)
        XCTAssertEqual(ema[0], sma[0], accuracy: 0.001)
    }

    func testEMAFollowsTrend() {
        // Prices rising → EMA should rise
        let rising = stride(from: 100.0, through: 120.0, by: 2.0).map { $0 }
        let ema = TechnicalIndicators.ema(prices: rising, period: 5)
        XCTAssertFalse(ema.isEmpty)
        XCTAssertGreaterThan(ema.last!, ema.first!)
    }

    // MARK: - RSI
    func testRSIAllGains() {
        // Prices that only go up → RSI should be near 100
        let prices = stride(from: 100.0, through: 120.0, by: 1.0).map { $0 }
        let rsi = TechnicalIndicators.rsi(prices: prices, period: 14)
        XCTAssertFalse(rsi.isEmpty)
        XCTAssertGreaterThan(rsi.last!, 80)
    }

    func testRSIAllLosses() {
        // Prices that only go down → RSI should be near 0
        let prices = stride(from: 120.0, through: 100.0, by: -1.0).map { $0 }
        let rsi = TechnicalIndicators.rsi(prices: prices, period: 14)
        XCTAssertFalse(rsi.isEmpty)
        XCTAssertLessThan(rsi.last!, 20)
    }

    func testRSIRange() {
        // RSI should always be 0–100
        let prices: [Double] = [100, 102, 101, 105, 103, 108, 104, 110, 107, 112,
                                109, 115, 111, 118, 114, 120, 116, 122, 118, 125]
        let rsi = TechnicalIndicators.rsi(prices: prices, period: 14)
        for value in rsi {
            XCTAssertGreaterThanOrEqual(value, 0)
            XCTAssertLessThanOrEqual(value, 100)
        }
    }

    func testRSIInsufficientData() {
        let result = TechnicalIndicators.rsi(prices: [1.0, 2.0, 3.0], period: 14)
        XCTAssertTrue(result.isEmpty)
    }

    // MARK: - MACD
    func testMACDReturnsNilForInsufficientData() {
        let shortPrices = Array(repeating: 100.0, count: 20)
        let result = TechnicalIndicators.macd(prices: shortPrices)
        XCTAssertNil(result)
    }

    func testMACDStructure() {
        let prices = (0..<60).map { 100.0 + Double($0) * 0.5 }
        guard let result = TechnicalIndicators.macd(prices: prices) else {
            XCTFail("MACD should return a result for 60 data points")
            return
        }
        XCTAssertFalse(result.macdLine.isEmpty)
        XCTAssertFalse(result.signalLine.isEmpty)
        XCTAssertFalse(result.histogram.isEmpty)
        XCTAssertEqual(result.histogram.count, result.signalLine.count)
    }

    func testMACDBullishTrend() {
        // Rapidly rising prices → MACD histogram should be positive at end
        let prices = (0..<60).map { 100.0 + Double($0) * 3.0 }
        guard let result = TechnicalIndicators.macd(prices: prices) else { return }
        XCTAssertGreaterThan(result.histogram.last!, 0)
    }
}
