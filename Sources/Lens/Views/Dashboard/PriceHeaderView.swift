import SwiftUI
import LensCore

struct PriceHeaderView: View {
    let ticker: BTCTicker?
    let isConnected: Bool

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                Circle()
                    .fill(isConnected ? Color.green : Color.gray)
                    .frame(width: 8, height: 8)
                Text("BTC / USDT")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let ticker {
                Text(ticker.formattedPrice)
                    .font(.system(size: 44, weight: .bold, design: .monospaced))
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText(value: ticker.price))

                HStack(spacing: 8) {
                    Label(
                        String(format: "%+.2f%%", ticker.priceChangePercent24h),
                        systemImage: ticker.isPositive ? "arrow.up.right" : "arrow.down.right"
                    )
                    .foregroundStyle(ticker.isPositive ? .green : .red)
                    .font(.subheadline.bold())

                    Text(ticker.priceChange24h.formatted(.currency(code: "USD").sign(strategy: .always())))
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                }
            } else {
                Text("获取价格中…")
                    .font(.system(size: 44, weight: .bold, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .redacted(reason: .placeholder)
            }
        }
        .animation(.spring(response: 0.4), value: ticker?.price)
    }
}
