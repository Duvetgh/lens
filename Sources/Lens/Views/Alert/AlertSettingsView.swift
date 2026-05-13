import SwiftUI
import LensCore

struct AlertSettingsView: View {
    @EnvironmentObject var notificationService: NotificationService
    @EnvironmentObject var viewModel: BitcoinViewModel

    @State private var upperText = ""
    @State private var lowerText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    permissionRow
                } header: {
                    Text("通知权限")
                }

                Section {
                    alertRow(
                        label: "价格上限",
                        systemImage: "arrow.up.circle",
                        color: .green,
                        text: $upperText,
                        current: notificationService.upperAlert
                    ) {
                        notificationService.upperAlert = Double(upperText)
                        upperText = ""
                    } onClear: {
                        notificationService.upperAlert = nil
                    }

                    alertRow(
                        label: "价格下限",
                        systemImage: "arrow.down.circle",
                        color: .red,
                        text: $lowerText,
                        current: notificationService.lowerAlert
                    ) {
                        notificationService.lowerAlert = Double(lowerText)
                        lowerText = ""
                    } onClear: {
                        notificationService.lowerAlert = nil
                    }
                } header: {
                    Text("价格提醒")
                } footer: {
                    Text("当价格触达设定值时，会发送本地通知提醒您。")
                }

                if let price = viewModel.currentTicker?.price {
                    Section("当前价格参考") {
                        LabeledContent("BTC/USDT", value: price.formatted(.currency(code: "USD")))
                    }
                }
            }
            .navigationTitle("价格提醒")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var permissionRow: some View {
        HStack {
            Image(systemName: notificationService.isAuthorized ? "bell.fill" : "bell.slash")
                .foregroundStyle(notificationService.isAuthorized ? .green : .secondary)
            Text(notificationService.isAuthorized ? "通知已开启" : "通知未开启")
            Spacer()
            if !notificationService.isAuthorized {
                Button("开启") {
                    Task { await notificationService.requestAuthorization() }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
        }
    }

    @ViewBuilder
    private func alertRow(
        label: String,
        systemImage: String,
        color: Color,
        text: Binding<String>,
        current: Double?,
        onSet: @escaping () -> Void,
        onClear: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: systemImage).foregroundStyle(color)
                Text(label)
                Spacer()
                if let current {
                    Text(current.formatted(.currency(code: "USD")))
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                    Button("清除", role: .destructive, action: onClear)
                        .font(.caption)
                }
            }

            HStack {
                TextField("输入价格（如 100000）", text: text)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)

                Button("设置") { onSet() }
                    .buttonStyle(.bordered)
                    .disabled(Double(text.wrappedValue) == nil)
            }
        }
        .padding(.vertical, 4)
    }
}
