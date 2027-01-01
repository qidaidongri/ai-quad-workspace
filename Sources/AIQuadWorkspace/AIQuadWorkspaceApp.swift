#if os(macOS)
import SwiftUI

@main
struct AIQuadWorkspaceApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup("AI Quad Workspace") {
            ContentView()
                .environmentObject(model)
                .frame(minWidth: 520, minHeight: 640)
        }
        .defaultSize(width: 720, height: 860)
        .commands {
            CommandMenu("工作区") {
                Button("重新对齐") {
                    model.realignWindows()
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])

                Button("对比") {
                    model.openComparison()
                }
                .keyboardShortcut("d", modifiers: [.command, .shift])

                Button("回到四分区") {
                    model.returnToQuad()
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
        print("AI Quad Workspace 仅支持 macOS。请在 Mac 上运行 ./start-mac.sh。")
    }
}
#endif
