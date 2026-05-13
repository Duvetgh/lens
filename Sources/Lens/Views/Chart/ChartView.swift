import SwiftUI
import Charts
import LensCore

struct ChartView: View {
    @EnvironmentObject var viewModel: BitcoinViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TimeframePicker(selected: viewModel.selectedTimeframe) { tf in
                    viewModel.selectTimeframe(tf)
                }
                .padding(.horizontal)
                .padding(.top, 8)

                if viewModel.isLoadingOHLC && viewModel.ohlcData.isEmpty {
                    Spacer()
                    ProgressView("加载中…")
                    Spacer()
                } else {
                    priceChart
                        .padding()
                }
            }
            .navigationTitle("价格走势")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    @ViewBuilder
    private var priceChart: some View {
        let data = viewModel.ohlcData
        let ma20 = viewModel.ma20Values
        let ma50 = viewModel.ma50Values

        Chart {
            ForEach(data) { candle in
                LineMark(
                    x: .value("时间", candle.timestamp),
                    y: .value("收盘", candle.close)
                )
                .foregroundStyle(Color.accentColor)
                .lineStyle(StrokeStyle(lineWidth: 2))
            }

            ForEach(ma20, id: \.0) { date, value in
                LineMark(
                    x: .value("时间", date),
                    y: .value("MA20", value)
                )
                .foregroundStyle(.orange.opacity(0.8))
                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 2]))
            }

            ForEach(ma50, id: \.0) { date, value in
                LineMark(
                    x: .value("时间", date),
                    y: .value("MA50", value)
                )
                .foregroundStyle(.purple.opacity(0.8))
                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 2]))
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                AxisValueLabel(format: xAxisFormat, centered: false)
                    .font(.caption2)
            }
        }
        .chartYAxis {
            AxisMarks(values: .automatic(desiredCount: 5)) { value in
                AxisValueLabel {
                    if let d = value.as(Double.self) {
                        Text(d.formatted(.currency(code: "USD").precision(.fractionLength(0))))
                            .font(.caption2)
                    }
                }
                AxisGridLine()
            }
        }
        .frame(height: 300)

        chartLegend
    }

    private var xAxisFormat: Date.FormatStyle {
        switch viewModel.selectedTimeframe {
        case .day1: return .dateTime.hour().minute()
        case .week1: return .dateTime.month().day()
        case .month1: return .dateTime.month().day()
        }
    }

    private var chartLegend: some View {
        HStack(spacing: 16) {
            legendItem(color: .accentColor, label: "价格")
            legendItem(color: .orange, label: "MA20")
            legendItem(color: .purple, label: "MA50")
        }
        .font(.caption)
        .padding(.top, 4)
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Rectangle()
                .fill(color)
                .frame(width: 16, height: 2)
            Text(label)
                .foregroundStyle(.secondary)
        }
    }
}

private struct TimeframePicker: View {
    let selected: Timeframe
    let onSelect: (Timeframe) -> Void

    var body: some View {
        HStack {
            ForEach(Timeframe.allCases) { tf in
                Button(tf.rawValue) { onSelect(tf) }
                    .font(.subheadline.bold())
                    .foregroundStyle(selected == tf ? .white : .primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        selected == tf ? Color.accentColor : Color.fill.tertiary,
                        in: Capsule()
                    )
                    .animation(.spring(response: 0.3), value: selected)
            }
        }
    }
}
