import SwiftUI
import LensCore

struct ContentView: View {
    @EnvironmentObject var viewModel: BitcoinViewModel

    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("行情", systemImage: "chart.line.uptrend.xyaxis")
                }

            ChartView()
                .tabItem {
                    Label("图表", systemImage: "candlestick.chart")
                }

            SignalDetailView()
                .tabItem {
                    Label("建议", systemImage: "lightbulb.max")
                }

            AlertSettingsView()
                .tabItem {
                    Label("提醒", systemImage: "bell")
                }
        }
        .overlay(alignment: .top) {
            if let error = viewModel.errorMessage {
                ErrorBanner(message: error)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .animation(.spring(), value: error)
            }
        }
    }
}

private struct ErrorBanner: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.caption)
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.red.opacity(0.9), in: RoundedRectangle(cornerRadius: 8))
            .padding(.top, 8)
    }
}
