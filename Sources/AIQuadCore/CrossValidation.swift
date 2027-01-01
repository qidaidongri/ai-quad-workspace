import Foundation

public struct CrossValidationDraft: Equatable, Sendable {
    public var originalPrompt: String
    public var replies: [DesktopAppID: String]
    public var anonymous: Bool
    public var target: DesktopAppID?

    public init(
        originalPrompt: String,
        replies: [DesktopAppID: String],
        anonymous: Bool = true,
        target: DesktopAppID? = nil
    ) {
        self.originalPrompt = originalPrompt
        self.replies = replies
        self.anonymous = anonymous
        self.target = target
    }
}

/// 把三个回复整理成回答 A/B/C，可匿名，再发给指定的一个窗口。
public enum CrossValidationTemplate: Sendable {
    public static let orderedApps: [DesktopAppID] = [.gemini, .chatGPT, .grokBot]

    public static func heading(for app: DesktopAppID, anonymous: Bool) -> String {
        if anonymous {
            return "回答 \(app.answerLetter)："
        }
        return "回答 \(app.answerLetter)（\(app.displayName)）："
    }

    public static func body(for app: DesktopAppID, replies: [DesktopAppID: String]) -> String {
        let text = replies[app]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if text.isEmpty {
            return "（未能读取到这一轮回复）"
        }
        return text
    }

    public static func render(_ draft: CrossValidationDraft) -> String {
        var lines: [String] = [
            "请交叉验证下面三个回答。指出共识、分歧，以及你认为更可靠的结论。"
        ]

        let prompt = draft.originalPrompt.trimmingCharacters(in: .whitespacesAndNewlines)
        if !prompt.isEmpty {
            lines.append("")
            lines.append("原问题：")
            lines.append(prompt)
        }

        for app in orderedApps {
            lines.append("")
            lines.append(heading(for: app, anonymous: draft.anonymous))
            lines.append(body(for: app, replies: draft.replies))
        }

        return lines.joined(separator: "\n")
    }

    public static func containsBotName(_ text: String) -> Bool {
        DesktopAppID.allCases.contains { text.contains($0.displayName) }
    }

    public static func canSend(_ draft: CrossValidationDraft) -> Bool {
        draft.target != nil
    }
}
