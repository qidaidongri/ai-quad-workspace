#if os(macOS)
import AppKit
import AIQuadCore
import ApplicationServices
import Foundation

/// 通过辅助功能读写三个桌面窗口。填字、发送、提取最新回复均未在 Mac 实机验证。
struct ConversationBridge {
    private let aligner = WindowAligner()

    func readComposerText(app: DesktopAppID) -> ReplyCapture {
        guard let window = aligner.mainWindow(for: app) else {
            return .unreadable(reason: "没有读到 \(app.displayName) 窗口。")
        }
        guard let composer = AXHelpers.findComposer(in: window) else {
            return .unreadable(reason: "没有找到 \(app.displayName) 的输入框。")
        }
        let text = AXHelpers.stringAttribute(composer, kAXValueAttribute as String) ?? ""
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return .unreadable(reason: "\(app.displayName) 输入框为空，未能读取。")
        }
        return .extracted(text)
    }

    func readWindowText(app: DesktopAppID) -> ReplyCapture {
        guard let window = aligner.mainWindow(for: app) else {
            return .unreadable(reason: "没有读到 \(app.displayName) 窗口。")
        }
        let text = AXHelpers.collectVisibleText(window)
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return .unreadable(reason: "\(app.displayName) 窗口文字为空，未能读取。")
        }
        return .extracted(text)
    }

    func fillComposer(app: DesktopAppID, text: String) -> IOOutcome {
        guard let window = aligner.mainWindow(for: app) else {
            return .failed("没有读到 \(app.displayName) 窗口，未能填字。")
        }
        guard let composer = AXHelpers.findComposer(in: window) else {
            return .failed("没有找到 \(app.displayName) 的输入框，未能填字。")
        }

        AXHelpers.raise(window)
        _ = AXHelpers.setValue(composer, text)
        if composerContains(composer, text) {
            return .confirmed("已确认输入框内容与待发送文字一致")
        }

        Self.copyToClipboard(text)
        pasteIntoFocusedField()
        Thread.sleep(forTimeInterval: 0.25)
        if composerContains(composer, text) {
            return .confirmed("已通过粘贴确认输入框内容")
        }

        return .failed("未能确认文字已填入 \(app.displayName) 输入框。")
    }

    func sendComposer(app: DesktopAppID, expectedText: String) -> IOOutcome {
        guard let window = aligner.mainWindow(for: app) else {
            return .failed("没有读到 \(app.displayName) 窗口，未能发送。")
        }
        guard let composer = AXHelpers.findComposer(in: window) else {
            return .failed("没有找到输入框，未能发送。")
        }
        guard composerContains(composer, expectedText) else {
            return .failed("发送前输入框内容与待发送文字不一致，已停止，避免误发。")
        }

        if let button = AXHelpers.findSendButton(in: window), AXHelpers.press(button) {
            Thread.sleep(forTimeInterval: 0.35)
            if composerLooksCleared(composer, previous: expectedText) {
                return .confirmed("已点击发送，且输入框不再保留原文")
            }
        }

        pressReturn()
        Thread.sleep(forTimeInterval: 0.35)
        if composerLooksCleared(composer, previous: expectedText) {
            return .confirmed("已回车发送，且输入框不再保留原文")
        }

        return .unconfirmed("已尝试发送，但无法确认 \(app.displayName) 已经发出。")
    }

    static func copyToClipboard(_ text: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    private func composerContains(_ composer: AXUIElement, _ text: String) -> Bool {
        let value = AXHelpers.stringAttribute(composer, kAXValueAttribute as String) ?? ""
        return value.contains(text) || value.trimmingCharacters(in: .whitespacesAndNewlines) == text
    }

    private func composerLooksCleared(_ composer: AXUIElement, previous: String) -> Bool {
        let value = (AXHelpers.stringAttribute(composer, kAXValueAttribute as String) ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if value.isEmpty { return true }
        return !value.contains(previous)
    }

    private func pasteIntoFocusedField() {
        postKey(virtualKey: 0x09, flags: .maskCommand) // V
    }

    private func pressReturn() {
        postKey(virtualKey: 0x24, flags: [])
    }

    private func postKey(virtualKey: CGKeyCode, flags: CGEventFlags) {
        let source = CGEventSource(stateID: .hidSystemState)
        let down = CGEvent(keyboardEventSource: source, virtualKey: virtualKey, keyDown: true)
        let up = CGEvent(keyboardEventSource: source, virtualKey: virtualKey, keyDown: false)
        down?.flags = flags
        up?.flags = flags
        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
    }
}
#endif
