import Foundation

/// Chromium contenteditable 输入框经常把文字放在子 AXStaticText 里，而不是自身 AXValue。
public enum ComposerText: Sendable {
    public static func resolvedText(primary: String, childStaticTexts: [String]) -> String {
        let trimmedPrimary = primary.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedPrimary.isEmpty {
            return primary
        }

        var parts: [String] = []
        var seen = Set<String>()
        for piece in childStaticTexts {
            let trimmed = piece.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty { continue }
            if seen.contains(trimmed) { continue }
            seen.insert(trimmed)
            parts.append(trimmed)
        }
        return parts.joined(separator: "\n")
    }
}
