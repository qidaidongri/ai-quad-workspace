#if os(macOS)
import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        AppActivation.becomeForegroundApp()
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        NSApplication.shared.windows.first?.makeKeyAndOrderFront(nil)
    }
}

enum AppActivation {
    static func becomeForegroundApp() {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
        NSApplication.shared.windows.first?.makeKeyAndOrderFront(nil)
    }
}

@main
struct AIQuadWorkspaceApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup("KentBuddy") {
            ContentView()
                .environmentObject(model)
                .frame(minWidth: 360, minHeight: 640)
        }
        .defaultSize(width: 420, height: 860)
        .commands {
            CommandMenu("工作区") {
                Button("重新对齐当前窗口") {
                    model.realignCurrentWindow()
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])

                Button("并排对比") {
                    model.selectComparisonTab()
                }
                .keyboardShortcut("d", modifiers: [.command, .shift])

                Button("回到当前模型") {
                    model.returnToSplit()
                }
                .keyboardShortcut("b", modifiers: [.command, .shift])
            }
        }
    }
}
#else
@main
struct AIQuadWorkspaceApp {
    static func main() {
        print("KentBuddy 仅支持 macOS。请在 Mac 上运行 ./build-mac-app.sh 后打开 KentBuddy.app。")
    }
}
#endif
