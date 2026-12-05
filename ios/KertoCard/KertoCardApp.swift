import SwiftUI
import UIKit

@main
struct KertoCardApp: App {
    @StateObject private var security = AppSecurity()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(security)
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
                    security.didBecomeInactive()
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                    security.didBecomeActive()
                }
        }
    }
}
