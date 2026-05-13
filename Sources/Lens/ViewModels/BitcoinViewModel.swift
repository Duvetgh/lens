import Foundation
import Combine
import LensCore

@MainActor
final class BitcoinViewModel: ObservableObject {
    @Published var currentTicker: BTCTicker?
    @Published var ohlcData: [OHLCData] = []
    @Published var marketStats: MarketStats?
    @Published var signal: TradingSignal?
    @Published var selectedTimeframe: Timeframe = .day1
    @Published var isConnected = false
    @Published var isLoadingOHLC = false
    @Published var errorMessage: String?

    @Published var ma20Values: [(Date, Double)] = []
    @Published var ma50Values: [(Date, Double)] = []

    private let wsService = BinanceWebSocketService()
    private let cgService = CoinGeckoService()
    private var wsTask: Task<Void, Never>?
    private var refreshTask: Task<Void, Never>?

    func start() {
        startWebSocket()
        Task { await loadOHLC() }
        Task { await loadMarketStats() }
        startPeriodicRefresh()
    }

    func stop() {
        wsTask?.cancel()
        refreshTask?.cancel()
        Task { await wsService.stop() }
    }

    func selectTimeframe(_ tf: Timeframe) {
        selectedTimeframe = tf
        Task { await loadOHLC() }
    }

    // MARK: - Private

    private func startWebSocket() {
        wsTask = Task {
            let stream = await wsService.tickerStream()
            for await ticker in stream {
                guard !Task.isCancelled else { break }
                self.currentTicker = ticker
                self.isConnected = true
                self.updateSignal(currentPrice: ticker.price)
            }
            self.isConnected = false
        }
    }

    private func loadOHLC() async {
        isLoadingOHLC = true
        errorMessage = nil
        do {
            let data = try await cgService.fetchOHLC(days: selectedTimeframe.coinGeckoDays)
            ohlcData = data
            computeOverlays()
            updateSignal(currentPrice: currentTicker?.price)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoadingOHLC = false
    }

    private func loadMarketStats() async {
        do {
            marketStats = try await cgService.fetchMarketStats()
        } catch {
            // Non-fatal; market stats are supplementary
        }
    }

    private func computeOverlays() {
        let closes = ohlcData.closePrices
        let dates = ohlcData.map(\.timestamp)

        let ma20Raw = TechnicalIndicators.ema(prices: closes, period: 20)
        let ma20Offset = closes.count - ma20Raw.count
        ma20Values = ma20Raw.enumerated().compactMap { i, val in
            let dateIdx = i + ma20Offset
            guard dateIdx < dates.count else { return nil }
            return (dates[dateIdx], val)
        }

        let ma50Raw = TechnicalIndicators.ema(prices: closes, period: 50)
        let ma50Offset = closes.count - ma50Raw.count
        ma50Values = ma50Raw.enumerated().compactMap { i, val in
            let dateIdx = i + ma50Offset
            guard dateIdx < dates.count else { return nil }
            return (dates[dateIdx], val)
        }
    }

    private func updateSignal(currentPrice: Double?) {
        guard !ohlcData.isEmpty else { return }
        signal = SignalEngine.analyze(ohlc: ohlcData, currentPrice: currentPrice)
    }

    private func startPeriodicRefresh() {
        refreshTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 5 * 60 * 1_000_000_000)
                await loadOHLC()
                await loadMarketStats()
            }
        }
    }
}
