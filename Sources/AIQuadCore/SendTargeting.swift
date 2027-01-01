import Foundation

/// 本次发送勾选范围。没勾选的窗口一律不动。
public struct SendSelection: Equatable, Sendable {
    public var gemini: Bool
    public var chatGPT: Bool
    public var grokBot: Bool

    public init(gemini: Bool = true, chatGPT: Bool = true, grokBot: Bool = true) {
        self.gemini = gemini
        self.chatGPT = chatGPT
        self.grokBot = grokBot
    }

    public func isSelected(_ app: DesktopAppID) -> Bool {
        switch app {
        case .gemini: return gemini
        case .chatGPT: return chatGPT
        case .grokBot: return grokBot
        }
    }

    public mutating func setSelected(_ app: DesktopAppID, _ selected: Bool) {
        switch app {
        case .gemini: gemini = selected
        case .chatGPT: chatGPT = selected
        case .grokBot: grokBot = selected
        }
    }

    public var selectedApps: [DesktopAppID] {
        DesktopAppID.allCases.filter { isSelected($0) }
    }

    public var untouchedApps: [DesktopAppID] {
        DesktopAppID.allCases.filter { !isSelected($0) }
    }

    public var hasAnySelection: Bool {
        !selectedApps.isEmpty
    }
}

public enum SendTargeting: Sendable {
    /// 只返回勾选的应用，保持 Gemini → ChatGPT → Grok Bot 顺序。
    public static func appsToSend(_ selection: SendSelection) -> [DesktopAppID] {
        selection.selectedApps
    }

    /// 没勾选的窗口，发送时不得读写。
    public static func appsToLeaveUntouched(_ selection: SendSelection) -> [DesktopAppID] {
        selection.untouchedApps
    }

    public static func canSend(prompt: String, selection: SendSelection) -> Bool {
        selection.hasAnySelection && !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
