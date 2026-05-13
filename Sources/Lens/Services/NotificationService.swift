import Foundation
import UserNotifications
import LensCore

@MainActor
final class NotificationService: ObservableObject {
    @Published var isAuthorized = false
    @Published var upperAlert: Double? = nil
    @Published var lowerAlert: Double? = nil

    private var lastNotifiedUpper = false
    private var lastNotifiedLower = false

    func requestAuthorization() async {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted
        } catch {
            isAuthorized = false
        }
    }

    func checkPrice(_ price: Double) {
        guard isAuthorized else { return }

        if let upper = upperAlert, price >= upper, !lastNotifiedUpper {
            sendNotification(
                title: "价格突破上限",
                body: "比特币价格 \(price.formatted(.currency(code: "USD"))) 已达到您设置的上限 \(upper.formatted(.currency(code: "USD")))"
            )
            lastNotifiedUpper = true
        } else if let upper = upperAlert, price < upper {
            lastNotifiedUpper = false
        }

        if let lower = lowerAlert, price <= lower, !lastNotifiedLower {
            sendNotification(
                title: "价格跌破下限",
                body: "比特币价格 \(price.formatted(.currency(code: "USD"))) 已跌至您设置的下限 \(lower.formatted(.currency(code: "USD")))"
            )
            lastNotifiedLower = true
        } else if let lower = lowerAlert, price > lower {
            lastNotifiedLower = false
        }
    }

    private func sendNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }
}
