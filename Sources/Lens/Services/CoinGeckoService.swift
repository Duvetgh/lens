import Foundation
import LensCore

actor CoinGeckoService {
    private let baseURL = "https://api.coingecko.com/api/v3"
    private let session: URLSession

    private var ohlcCache: [Int: (data: [OHLCData], fetchedAt: Date)] = [:]
    private var statsCache: (data: MarketStats, fetchedAt: Date)?
    private let ohlcCacheTTL: TimeInterval = 300
    private let statsCacheTTL: TimeInterval = 60

    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 30
        session = URLSession(configuration: config)
    }

    func fetchOHLC(days: Int) async throws -> [OHLCData] {
        if let cached = ohlcCache[days], Date().timeIntervalSince(cached.fetchedAt) < ohlcCacheTTL {
            return cached.data
        }

        let url = URL(string: "\(baseURL)/coins/bitcoin/ohlc?vs_currency=usd&days=\(days)")!
        let (data, response) = try await session.data(from: url)
        try validateResponse(response)

        guard let rawArray = try JSONSerialization.jsonObject(with: data) as? [[Double]] else {
            throw CoinGeckoError.invalidData
        }

        let ohlc = rawArray.compactMap { OHLCData.fromCoinGecko($0) }
            .sorted { $0.timestamp < $1.timestamp }

        ohlcCache[days] = (data: ohlc, fetchedAt: Date())
        return ohlc
    }

    func fetchMarketStats() async throws -> MarketStats {
        if let cached = statsCache, Date().timeIntervalSince(cached.fetchedAt) < statsCacheTTL {
            return cached.data
        }

        let urlStr = "\(baseURL)/coins/bitcoin?localization=false&tickers=false&community_data=false&developer_data=false"
        let url = URL(string: urlStr)!
        let (data, response) = try await session.data(from: url)
        try validateResponse(response)

        guard
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
            let stats = MarketStats(coinGeckoJSON: json)
        else { throw CoinGeckoError.invalidData }

        statsCache = (data: stats, fetchedAt: Date())
        return stats
    }

    private func validateResponse(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else { throw CoinGeckoError.invalidResponse }
        switch http.statusCode {
        case 200: break
        case 429: throw CoinGeckoError.rateLimited
        default: throw CoinGeckoError.httpError(http.statusCode)
        }
    }
}

enum CoinGeckoError: LocalizedError {
    case invalidData
    case invalidResponse
    case rateLimited
    case httpError(Int)

    var errorDescription: String? {
        switch self {
        case .invalidData: return "数据格式错误"
        case .invalidResponse: return "无效的服务器响应"
        case .rateLimited: return "请求频率超限，请稍后重试"
        case .httpError(let code): return "HTTP 错误：\(code)"
        }
    }
}
