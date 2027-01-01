import Foundation

/// 三个目标桌面应用。ChatGPT.app 的 bundle id 是 Codex 桌面版，没有单独的 Codex.app。
public enum DesktopAppID: String, CaseIterable, Identifiable, Codable, Hashable, Sendable {
    case gemini
    case chatGPT
    case grokBot

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .gemini: return "Gemini"
        case .chatGPT: return "ChatGPT"
        case .grokBot: return "Grok Bot"
        }
    }

    public var applicationName: String {
        switch self {
        case .gemini: return "Gemini"
        case .chatGPT: return "ChatGPT"
        case .grokBot: return "Grok Bot"
        }
    }

    public var bundleIdentifier: String {
        switch self {
        case .gemini: return "com.google.GeminiMacOS"
        case .chatGPT: return "com.openai.codex"
        case .grokBot: return "com.anysphere.sand"
        }
    }

    /// 对比页与交叉验证里固定的 A/B/C 顺序。
    public var answerLetter: String {
        switch self {
        case .gemini: return "A"
        case .chatGPT: return "B"
        case .grokBot: return "C"
        }
    }
}
