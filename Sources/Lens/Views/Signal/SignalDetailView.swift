import SwiftUI
import LensCore

struct SignalDetailView: View {
    @EnvironmentObject var viewModel: BitcoinViewModel

    var body: some View {
        NavigationStack {
            Group {
                if let signal = viewModel.signal {
                    signalContent(signal)
                } else {
                    emptyState
                }
            }
            .navigationTitle("操作建议")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    @ViewBuilder
    private func signalContent(_ signal: TradingSignal) -> some View {
        ScrollView {
            VStack(spacing: 20) {
                SignalSummaryCard(signal: signal)
                IndicatorList(indicators: signal.indicators)
                if !signal.reasons.isEmpty {
                    ReasonsCard(reasons: signal.reasons)
                }
                DisclaimerView()
            }
            .padding()
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.xyaxis.line")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("数据加载中")
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Summary Card
private struct SignalSummaryCard: View {
    let signal: TradingSignal

    var signalColor: Color {
        switch signal.type {
        case .strongBuy: return .green
        case .buy: return .mint
        case .hold: return .orange
        case .sell: return .pink
        case .strongSell: return .red
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            Text(signal.type.emoji)
                .font(.system(size: 56))

            Text(signal.type.rawValue)
                .font(.title.bold())
                .foregroundStyle(signalColor)

            ProgressView(value: signal.confidence)
                .tint(signalColor)
                .padding(.horizontal)

            HStack {
                Text("置信度")
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(signal.confidencePercent)%")
                    .bold()
            }
            .font(.subheadline)
            .padding(.horizontal)

            Text("更新于 \(signal.generatedAt.formatted(.relative(presentation: .named)))")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(20)
        .background(.fill.secondary, in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Indicator List
private struct IndicatorList: View {
    let indicators: [IndicatorState]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("指标详情")
                .font(.headline)
                .padding(.bottom, 2)

            ForEach(indicators, id: \.name) { indicator in
                IndicatorRow(indicator: indicator)
                if indicator.name != indicators.last?.name {
                    Divider()
                }
            }
        }
        .padding(16)
        .background(.fill.secondary, in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct IndicatorRow: View {
    let indicator: IndicatorState

    var dotColor: Color {
        switch indicator.isBullish {
        case true: return .green
        case false: return .red
        case nil: return .orange
        }
    }

    var body: some View {
        HStack {
            Circle()
                .fill(dotColor)
                .frame(width: 8, height: 8)
            Text(indicator.name)
                .font(.subheadline)
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(String(format: "%.2f", indicator.value))
                    .font(.subheadline.bold().monospaced())
                Text(indicator.interpretation)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - Reasons Card
private struct ReasonsCard: View {
    let reasons: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("分析依据")
                .font(.headline)

            Divider()

            ForEach(reasons, id: \.self) { reason in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.accentColor)
                        .font(.subheadline)
                    Text(reason)
                        .font(.subheadline)
                }
            }
        }
        .padding(16)
        .background(.fill.secondary, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Disclaimer
private struct DisclaimerView: View {
    var body: some View {
        Text("以上建议仅供参考，不构成投资建议。加密货币市场风险极高，请自行判断并承担投资风险。")
            .font(.caption)
            .foregroundStyle(.tertiary)
            .multilineTextAlignment(.center)
            .padding(.horizontal)
    }
}
