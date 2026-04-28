import AppKit
import SwiftUI

@main
struct PromptToWebAppApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup("Prompt To Web App") {
            ContentView(model: model)
                .frame(minWidth: 980, minHeight: 680)
        }
        .commands {
            CommandGroup(after: .appInfo) {
                Button("Check Backend Health") {
                    Task {
                        await model.checkBackendHealth()
                    }
                }
                .keyboardShortcut("h", modifiers: [.command, .shift])
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
}
