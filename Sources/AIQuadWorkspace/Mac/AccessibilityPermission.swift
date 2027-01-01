#if os(macOS)
import AppKit
import ApplicationServices
import Foundation

enum AccessibilityPermission {
    static func isTrusted(prompt: Bool) -> Bool {
        if prompt {
            return requestPermissionPrompt()
        }
        return AXIsProcessTrusted()
    }

    /// 弹出系统原生授权提示，并把当前应用注册进「系统与 App 保护覆盖」列表。
    @discardableResult
    static func requestPermissionPrompt() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    static func openAccessibilitySettings() {
        // Privacy_Accessibility 对应本机「隐私与安全性 → 系统与 App 保护覆盖」。
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else {
            return
        }
        NSWorkspace.shared.open(url)
    }

    static func revealAppInFinder() {
        NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
    }
}
#endif
