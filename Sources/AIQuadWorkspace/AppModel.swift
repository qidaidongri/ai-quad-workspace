#if os(macOS)
import Foundation
import AIQuadCore
import AppKit
import Combine

@MainActor
final class AppModel: ObservableObject {
    @Published var prompt: String = ""
    @Published var selection = SendSelection()
    @Published var session = WorkspaceSession()
    @Published var statuses: [DesktopAppID: AppRuntimeStatus]
    @Published var accessibilityTrusted: Bool = false
    @Published var banner: String = ""
    @Published var isBusy: Bool = false
    @Published var lastSentPrompt: String = ""
    @Published var comparisonAnonymous: Bool = true
    @Published var crossValidationTarget: DesktopAppID = .gemini
    @Published var manualReplyDrafts: [DesktopAppID: String] = [:]
    @Published var crossValidationPreview: String = ""

    #if os(macOS)
    private let launcher = AppLauncher()
    private let aligner = WindowAligner()
    private let bridge = ConversationBridge()
    private var parked = false
    #endif

    init() {
        var initial: [DesktopAppID: AppRuntimeStatus] = [:]
        for app in DesktopAppID.allCases {
            initial[app] = AppRuntimeStatus(app: app)
        }
        statuses = initial
        refreshCrossValidationPreview()
    }

    var repliesForComparison: [DesktopAppID: String] {
        var result: [DesktopAppID: String] = [:]
        for app in DesktopAppID.allCases {
            let manual = manualReplyDrafts[app]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if !manual.isEmpty {
                result[app] = manual
            } else {
                result[app] = statuses[app]?.lastReply.displayText ?? ""
            }
        }
        return result
    }

    var hasReadableReply: Bool {
        repliesForComparison.values.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    func bootstrap() {
        #if os(macOS)
        AppActivation.becomeForegroundApp()
        #endif
        refreshPermission(promptIfNeeded: true)
        #if os(macOS)
        Task { await launchAndAlignIfPossible() }
        #else
        banner = "当前不是 macOS，无法启动桌面窗口对齐。"
        #endif
    }

    func refreshPermission(promptIfNeeded: Bool) {
        #if os(macOS)
        accessibilityTrusted = AccessibilityPermission.isTrusted(prompt: promptIfNeeded)
        if accessibilityTrusted {
            if banner == AccessibilityNotice.unauthorizedMessage {
                banner = "已获得授权。"
            }
        } else if banner == AccessibilityNotice.unauthorizedMessage {
            banner = ""
        }
        #else
        accessibilityTrusted = false
        banner = ""
        #endif
    }

    func requestAccessibilityPermission() {
        #if os(macOS)
        accessibilityTrusted = AccessibilityPermission.requestPermissionPrompt()
        AccessibilityPermission.openAccessibilitySettings()
        if accessibilityTrusted {
            banner = "已获得授权。"
            realignCurrentWindow()
        }
        #endif
    }

    func revealAppInFinder() {
        #if os(macOS)
        AccessibilityPermission.revealAppInFinder()
        banner = "已在访达中显示 KentBuddy.app，可把它拖进「系统与 App 保护覆盖」列表。"
        #endif
    }

    func recheckPermissionAfterSettings() {
        let wasTrusted = accessibilityTrusted
        refreshPermission(promptIfNeeded: false)
        #if os(macOS)
        if accessibilityTrusted && !wasTrusted {
            banner = "已获得授权。"
            realignCurrentWindow()
        }
        #endif
    }

    func openAccessibilitySettings() {
        requestAccessibilityPermission()
    }

    func setSelected(_ app: DesktopAppID, _ selected: Bool) {
        selection.setSelected(app, selected)
    }

    func launchAndAlignIfPossible() async {
        #if os(macOS)
        isBusy = true
        defer { isBusy = false }

        for app in DesktopAppID.allCases {
            do {
                let running = try await launcher.launch(app)
                statuses[app]?.installed = true
                statuses[app]?.running = running
                statuses[app]?.lastAction = running ? "已启动或已在运行" : "启动后未检测到进程"
            } catch {
                statuses[app]?.installed = false
                statuses[app]?.running = false
                statuses[app]?.lastAction = error.localizedDescription
            }
        }

        refreshPermission(promptIfNeeded: false)
        if accessibilityTrusted {
            alignCurrentDesktopTab()
        }
        #endif
    }

    func realignWindows() {
        alignCurrentDesktopTab()
    }

    func realignCurrentWindow() {
        alignCurrentDesktopTab()
    }

    func alignCurrentDesktopTab() {
        #if os(macOS)
        refreshPermission(promptIfNeeded: false)
        guard accessibilityTrusted else {
            return
        }
        guard case .desktop(let app) = session.activeTab, session.mode == .split else {
            return
        }

        restoreParkedWindowsIfNeeded()
        let frames = ScreenGeometry.currentSplitFrames()
        ScreenGeometry.placeControlWindow(frames.control)

        var parkIndex = 0
        for other in DesktopAppID.allCases where other != app {
            _ = aligner.park(app: other, index: parkIndex)
            statuses[other]?.aligned = false
            statuses[other]?.lastAction = "当前未显示，已先挪开"
            parkIndex += 1
        }

        let result = aligner.align(app: app, to: frames.stage)
        statuses[app]?.aligned = result.isConfirmed
        statuses[app]?.lastAction = result.message
        launcher.activate(app)

        if result.isConfirmed {
            banner = "\(app.displayName) 已对齐到右侧大区。仍可单独拖走该窗口。"
        } else {
            banner = "\(app.displayName) 未能对齐：\(result.message)。可点「重新对齐当前窗口」。"
        }
        #endif
    }

    func sendPrompt() {
        Task { await sendPromptAsync() }
    }

    func sendPromptAsync() async {
        let text = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard SendTargeting.canSend(prompt: text, selection: selection) else {
            banner = selection.hasAnySelection ? "请先输入要发送的内容。" : "请先勾选要发送的窗口。"
            return
        }

        #if os(macOS)
        refreshPermission(promptIfNeeded: false)
        guard accessibilityTrusted else {
            return
        }

        isBusy = true
        defer { isBusy = false }

        lastSentPrompt = text
        var notes: [String] = []

        for app in SendTargeting.appsToLeaveUntouched(selection) {
            statuses[app]?.lastAction = "未勾选，本次未改动"
        }

        for app in SendTargeting.appsToSend(selection) {
            let before = bridge.readWindowText(app: app)
            statuses[app]?.lastWindowText = before.displayText
            statuses[app]?.lastReadCount = before.displayText.count

            let fill = bridge.fillComposer(app: app, text: text)
            if !fill.isConfirmed {
                statuses[app]?.needsManualFallback = true
                statuses[app]?.lastAction = fill.message
                ConversationBridge.copyToClipboard(text)
                notes.append("\(app.displayName) 未能确认填入，原文已复制到剪贴板，请手动粘贴。")
                continue
            }

            let sent = bridge.sendComposer(app: app, expectedText: text)
            statuses[app]?.lastAction = sent.message
            if !sent.isConfirmed {
                statuses[app]?.needsManualFallback = true
                ConversationBridge.copyToClipboard(text)
                notes.append("\(app.displayName) 未能确认已发出，请在该窗口手动发送。")
                continue
            }

            try? await Task.sleep(nanoseconds: 1_200_000_000)
            captureReply(for: app, before: before.displayText, prompt: text)
        }

        if notes.isEmpty {
            banner = "已向勾选窗口的当前对话发送。回复仍显示在各自真实窗口中。读回复若不准，请重新读取或手动复制。"
        } else {
            banner = notes.joined(separator: " ")
        }
        refreshCrossValidationPreview()
        #else
        banner = "当前不是 macOS，不能向桌面窗口发送。"
        #endif
    }

    func reread(_ app: DesktopAppID) {
        #if os(macOS)
        refreshPermission(promptIfNeeded: false)
        guard accessibilityTrusted else {
            return
        }
        let snapshot = bridge.readWindowText(app: app)
        statuses[app]?.lastWindowText = snapshot.displayText
        statuses[app]?.lastReadCount = snapshot.displayText.count
        if snapshot.hasAnyText {
            if lastSentPrompt.isEmpty {
                statuses[app]?.lastReply = .uncertain(
                    reason: "已重新读取窗口文字，但还没有本轮提问可用来分离最新回复。",
                    rawText: snapshot.displayText
                )
            } else {
                statuses[app]?.lastReply = ReplyExtraction.extractLatestRound(
                    before: "",
                    after: snapshot.displayText,
                    prompt: lastSentPrompt
                )
            }
            statuses[app]?.lastAction = "已重新读取 \(snapshot.displayText.count) 字"
            statuses[app]?.needsManualFallback = !(statuses[app]?.lastReply.isReliable ?? false)
        } else {
            statuses[app]?.lastReply = snapshot
            statuses[app]?.lastAction = "重新读取失败"
            statuses[app]?.needsManualFallback = true
        }
        refreshCrossValidationPreview()
        #endif
    }

    func copyPromptToClipboard() {
        #if os(macOS)
        ConversationBridge.copyToClipboard(prompt)
        banner = "当前输入已复制到剪贴板，可到目标窗口手动粘贴。"
        #endif
    }

    func copyReply(_ app: DesktopAppID) {
        #if os(macOS)
        let text = repliesForComparison[app] ?? ""
        guard !text.isEmpty else {
            banner = "\(app.displayName) 还没有可复制的回复。"
            return
        }
        ConversationBridge.copyToClipboard(text)
        banner = "已复制 \(app.displayName) 的回复。"
        #endif
    }

    func applyManualReply(_ app: DesktopAppID) {
        let text = manualReplyDrafts[app]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if text.isEmpty {
            statuses[app]?.lastAction = "手动粘贴为空，未当作已读取。"
            return
        }
        statuses[app]?.lastReply = .extracted(text)
        statuses[app]?.needsManualFallback = false
        statuses[app]?.lastAction = "已采用手动粘贴的回复"
        refreshCrossValidationPreview()
    }

    func takeChatGPTDraft() {
        #if os(macOS)
        refreshPermission(promptIfNeeded: false)
        guard accessibilityTrusted else {
            return
        }
        switch bridge.readComposerText(app: .chatGPT) {
        case .extracted(let text):
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                banner = ChatGPTDraftNotice.unread
                return
            }
            prompt = text
            banner = "已从 ChatGPT 输入框取到草稿，可勾选窗口后发送。"
        case .uncertain, .unreadable:
            banner = ChatGPTDraftNotice.unread
        }
        #endif
    }

    func pasteFromClipboard() {
        #if os(macOS)
        let text = NSPasteboard.general.string(forType: .string) ?? ""
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            banner = ChatGPTDraftNotice.emptyClipboard
            return
        }
        prompt = text
        banner = "已从剪贴板粘贴到输入区。"
        #endif
    }

    func selectDesktopTab(_ app: DesktopAppID) {
        session = WorkspaceReducer.reduce(session, event: .selectDesktopTab(app))
        alignCurrentDesktopTab()
    }

    func selectComparisonTab() {
        session = WorkspaceReducer.reduce(session, event: .selectComparisonTab)
        #if os(macOS)
        parkDesktopWindowsForComparison()
        ScreenGeometry.placeComparisonWindow()
        AppActivation.becomeForegroundApp()
        #endif
        banner = "并排对比已打开。三个独立窗口已先挪开。点上方模型标签可回到右侧大区。"
    }

    func openComparison() {
        selectComparisonTab()
    }

    func returnToSplit() {
        session = WorkspaceReducer.reduce(session, event: .requestReturnToSplit)
        alignCurrentDesktopTab()
        banner = "已回到 \(session.focusedApp.displayName)，并重新对齐右侧窗口。原对话可继续。"
    }

    func returnToQuad() {
        returnToSplit()
    }

    func openCrossValidation() {
        session = WorkspaceReducer.reduce(session, event: .requestCrossValidation)
        if let error = session.lastError {
            banner = error
            return
        }
        refreshCrossValidationPreview()
    }

    func backToComparison() {
        session = WorkspaceReducer.reduce(session, event: .requestBackToComparison)
        refreshCrossValidationPreview()
    }

    func selectTab(_ app: DesktopAppID) {
        session = WorkspaceReducer.reduce(session, event: .highlightReplyColumn(app))
    }

    func refreshCrossValidationPreview() {
        let draft = CrossValidationDraft(
            originalPrompt: lastSentPrompt.isEmpty ? prompt : lastSentPrompt,
            replies: repliesForComparison,
            anonymous: comparisonAnonymous,
            target: crossValidationTarget
        )
        crossValidationPreview = CrossValidationTemplate.render(draft)
    }

    func sendCrossValidation() {
        Task { await sendCrossValidationAsync() }
    }

    func sendCrossValidationAsync() async {
        refreshCrossValidationPreview()
        let draft = CrossValidationDraft(
            originalPrompt: lastSentPrompt.isEmpty ? prompt : lastSentPrompt,
            replies: repliesForComparison,
            anonymous: comparisonAnonymous,
            target: crossValidationTarget
        )
        guard CrossValidationTemplate.canSend(draft) else {
            banner = "请指定要把交叉验证发给哪一个窗口。"
            return
        }

        #if os(macOS)
        refreshPermission(promptIfNeeded: false)
        guard accessibilityTrusted else {
            return
        }

        isBusy = true
        defer { isBusy = false }

        let target = crossValidationTarget
        let text = crossValidationPreview
        let fill = bridge.fillComposer(app: target, text: text)
        if !fill.isConfirmed {
            ConversationBridge.copyToClipboard(text)
            statuses[target]?.needsManualFallback = true
            statuses[target]?.lastAction = fill.message
            banner = "交叉验证未能确认填入 \(target.displayName)，全文已复制，请手动粘贴。"
            return
        }

        let sent = bridge.sendComposer(app: target, expectedText: text)
        statuses[target]?.lastAction = sent.message
        if sent.isConfirmed {
            banner = "交叉验证已发到 \(target.displayName) 当前打开的对话。"
        } else {
            ConversationBridge.copyToClipboard(text)
            statuses[target]?.needsManualFallback = true
            banner = "交叉验证未能确认已发出，全文已复制，请在 \(target.displayName) 手动发送。"
        }
        #endif
    }

    #if os(macOS)
    private func captureReply(for app: DesktopAppID, before: String, prompt: String) {
        let after = bridge.readWindowText(app: app)
        statuses[app]?.lastWindowText = after.displayText
        statuses[app]?.lastReadCount = after.displayText.count
        let extracted = ReplyExtraction.extractLatestRound(
            before: before,
            after: after.displayText,
            prompt: prompt
        )
        statuses[app]?.lastReply = extracted
        statuses[app]?.needsManualFallback = !extracted.isReliable
        if extracted.isReliable {
            statuses[app]?.lastAction = "已发送，并提取到这一轮回复"
        } else {
            statuses[app]?.lastAction = extractedFailureMessage(extracted)
        }
    }

    private func extractedFailureMessage(_ capture: ReplyCapture) -> String {
        switch capture {
        case .extracted:
            return "已提取回复"
        case .uncertain(let reason, _):
            return reason
        case .unreadable(let reason):
            return reason
        }
    }

    private func parkDesktopWindowsForComparison() {
        refreshPermission(promptIfNeeded: false)
        guard accessibilityTrusted else {
            return
        }
        var index = 0
        for app in DesktopAppID.allCases {
            _ = aligner.park(app: app, index: index)
            index += 1
        }
        parked = true
    }

    private func restoreParkedWindowsIfNeeded() {
        guard parked else { return }
        parked = false
    }
    #endif
}
#endif
