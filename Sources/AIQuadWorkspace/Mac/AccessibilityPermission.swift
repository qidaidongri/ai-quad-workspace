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

    /// 弹出 macOS 原生辅助功能授权提示，并把当前应用注册进辅助功能列表。
    @discardableResult
    static func requestPermissionPrompt() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    static func openAccessibilitySettings() {
        // 只打开「辅助功能」页。不要用 PrivacySecurity.extension，那会停在「系统与 App 保护覆盖」。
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
