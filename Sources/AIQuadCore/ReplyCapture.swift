import Foundation

/// 读取或提取结果。读不准时必须标明，不能假装已经读到。
public enum ReplyCapture: Equatable, Sendable {
    case extracted(String)
    case uncertain(reason: String, rawText: String)
    case unreadable(reason: String)

    public var displayText: String {
        switch self {
        case .extracted(let text):
            return text
        case .uncertain(_, let rawText):
            return rawText
        case .unreadable:
            return ""
        }
    }

    public var isReliable: Bool {
        if case .extracted = self { return true }
        return false
    }

    public var hasAnyText: Bool {
        !displayText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

public enum IOOutcome: Equatable, Sendable {
    case confirmed(String)
    case unconfirmed(String)
    case failed(String)

    public var isConfirmed: Bool {
        if case .confirmed = self { return true }
        return false
    }

    public var message: String {
        switch self {
        case .confirmed(let text), .unconfirmed(let text), .failed(let text):
            return text
        }
    }
}

/// 从发送前后的窗口文字里尽量取出最新一轮回复。启发式，Mac 实机未验证。
public enum ReplyExtraction: Sendable {
    public static func extractLatestRound(
        before: String,
        after: String,
        prompt: String
    ) -> ReplyCapture {
        let afterTrimmed = after.trimmingCharacters(in: .whitespacesAndNewlines)
        if afterTrimmed.isEmpty {
            return .unreadable(reason: "窗口文字为空，未能读取回复。")
        }

        if after == before {
            return .uncertain(
                reason: "发送后窗口文字没有变化，不能确认已出现新回复。",
                rawText: after
            )
        }

        let promptTrimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        if !promptTrimmed.isEmpty, let range = after.range(of: promptTrimmed, options: .backwards) {
            let tail = String(after[range.upperBound...])
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if tail.isEmpty {
                return .uncertain(
                    reason: "已看到提问，但还没有读到这一轮回复。",
                    rawText: after
                )
            }
            return .extracted(tail)
        }

        if after.hasPrefix(before) {
            let suffix = String(after.dropFirst(before.count))
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !suffix.isEmpty {
                return .extracted(suffix)
            }
        }

        return .uncertain(
            reason: "无法可靠分离最新一轮回复，请重新读取或手动复制。",
            rawText: after
        )
    }
}
