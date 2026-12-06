import SwiftUI

@main
struct KertoCardMacApp: App {
    var body: some Scene {
        WindowGroup {
            MacContentView()
                .frame(minWidth: 980, minHeight: 680)
                .preferredColorScheme(.dark)
        }
        .defaultSize(width: 1440, height: 920)
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) { }
            CommandGroup(after: .windowSize) {
                Button("Reload KERTO CARD") {
                    NotificationCenter.default.post(name: .kertoReload, object: nil)
                }
                .keyboardShortcut("r", modifiers: .command)
            }
        }
    }
}

extension Notification.Name {
    static let kertoReload = Notification.Name("KertoReloadWebStudio")
}
