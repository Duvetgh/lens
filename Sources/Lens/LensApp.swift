// Entry point for the iOS Xcode app target.
// In Xcode: set this file as the @main entry by adding @main before LensApp,
// or use the standard UIApplicationMain via Info.plist.
import SwiftUI
import LensCore

struct LensApp: App {
    @StateObject private var viewModel = BitcoinViewModel()
    @StateObject private var notificationService = NotificationService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .environmentObject(notificationService)
                .onAppear {
                    viewModel.start()
                    Task { await notificationService.requestAuthorization() }
                }
                .onDisappear {
                    viewModel.stop()
                }
        }
    }
}
