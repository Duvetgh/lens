import Foundation
import LensCore

actor BinanceWebSocketService {
    private var webSocketTask: URLSessionWebSocketTask?
    private var continuation: AsyncStream<BTCTicker>.Continuation?
    private var reconnectCount = 0
    private let maxReconnects = 5
    private var isRunning = false

    private let streamURL = URL(string: "wss://stream.binance.com:9443/ws/btcusdt@ticker")!

    func tickerStream() -> AsyncStream<BTCTicker> {
        AsyncStream { continuation in
            self.continuation = continuation
            continuation.onTermination = { [weak self] _ in
                Task { await self?.stop() }
            }
            Task { await self.connect() }
        }
    }

    func stop() {
        isRunning = false
        webSocketTask?.cancel(with: .normalClosure, reason: nil)
        webSocketTask = nil
        continuation?.finish()
        continuation = nil
    }

    private func connect() {
        isRunning = true
        reconnectCount = 0
        startConnection()
    }

    private func startConnection() {
        let session = URLSession(configuration: .default)
        webSocketTask = session.webSocketTask(with: streamURL)
        webSocketTask?.resume()
        receiveLoop()
    }

    private func receiveLoop() {
        guard isRunning else { return }
        webSocketTask?.receive { [weak self] result in
            Task {
                guard let self else { return }
                switch result {
                case .success(let message):
                    await self.handleMessage(message)
                    await self.receiveLoop()
                case .failure:
                    await self.scheduleReconnect()
                }
            }
        }
    }

    private func handleMessage(_ message: URLSessionWebSocketTask.Message) {
        let data: Data
        switch message {
        case .data(let d): data = d
        case .string(let s): guard let d = s.data(using: .utf8) else { return }; data = d
        @unknown default: return
        }

        guard
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let ticker = BTCTicker(binanceJSON: json)
        else { return }

        continuation?.yield(ticker)
    }

    private func scheduleReconnect() async {
        guard isRunning, reconnectCount < maxReconnects else {
            continuation?.finish()
            return
        }
        let delay = pow(2.0, Double(reconnectCount))
        reconnectCount += 1
        try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        startConnection()
    }
}
