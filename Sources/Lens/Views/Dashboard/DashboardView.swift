import SwiftUI
import LensCore

struct DashboardView: View {
    @EnvironmentObject var viewModel: BitcoinViewModel
    @EnvironmentObject var notificationService: NotificationService

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    PriceHeaderView(
                        ticker: viewModel.currentTicker,
                        isConnected: viewModel.isConnected
                    )
                    .padding(.top, 8)

                    if let signal = viewModel.signal {
                        SignalBadge(signal: signal)
                    }

                    if let ticker = viewModel.currentTicker {
                        StatsGrid(ticker: ticker)
                    }

                    if let stats = viewModel.marketStats {
                        MarketStatsCard(stats: stats)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationTitle("比特币行情")
            .navigationBarTitleDisplayMode(.inline)
            .refreshable {
                viewModel.selectTimeframe(viewModel.selectedTimeframe)
            }
        }
        .onChange(of: viewModel.currentTicker?.price) { _, price in
            if let price {
                notificationService.checkPrice(price)
            }
        }
    }
}

// MARK: - Signal Badge
private struct SignalBadge: View {
    let signal: TradingSignal

    var color: Color {
        switch signal.type {
        case .strongBuy: return .green
        case .buy: return .mint
        case .hold: return .orange
        case .sell: return .pink
        case .strongSell: return .red
        }
    }

    var body: some View {
        HStack {
            Text(signal.type.emoji)
            VStack(alignment: .leading, spacing: 2) {
                Text(signal.type.rawValue)
                    .font(.headline.bold())
                Text("置信度 \(signal.confidencePercent)%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
                .font(.caption)
        }
        .padding(14)
        .background(color.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.3)))
    }
}

// MARK: - Stats Grid
private struct StatsGrid: View {
    let ticker: BTCTicker

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCell(label: "24H 最高", value: ticker.high24h.formatted(.currency(code: "USD")))
            StatCell(label: "24H 最低", value: ticker.low24h.formatted(.currency(code: "USD")))
            StatCell(label: "24H 成交量", value: String(format: "%.0f BTC", ticker.volume24h))
            StatCell(label: "成交额", value: formatBillion(ticker.quoteVolume24h))
        }
    }

    private func formatBillion(_ value: Double) -> String {
        value >= 1_000_000_000
            ? String(format: "$%.2fB", value / 1_000_000_000)
            : String(format: "$%.0fM", value / 1_000_000)
    }
}

private struct StatCell: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.fill.tertiary, in: RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Market Stats Card
private struct MarketStatsCard: View {
    let stats: MarketStats

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("市场概览")
                .font(.headline)

            Divider()

            row("市值", stats.formattedMarketCap)
            row("24H 交易额", stats.formattedVolume)
            row("7D 涨跌", pctText(stats.priceChangePercent7d))
            row("30D 涨跌", pctText(stats.priceChangePercent30d))
            row("历史最高", stats.allTimeHigh.formatted(.currency(code: "USD")))
        }
        .padding(14)
        .background(.fill.secondary, in: RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary).font(.subheadline)
            Spacer()
            Text(value).font(.subheadline.bold())
        }
    }

    private func pctText(_ pct: Double) -> String {
        String(format: "%+.2f%%", pct)
    }
}
