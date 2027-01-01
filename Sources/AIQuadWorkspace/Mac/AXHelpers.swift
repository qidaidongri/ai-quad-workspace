#if os(macOS)
import AIQuadCore
import ApplicationServices
import CoreFoundation
import Foundation

enum AXHelpers {
    static func copyAttribute(_ element: AXUIElement, _ attribute: String) -> AnyObject? {
        var value: AnyObject?
        let result = AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
        guard result == .success else { return nil }
        return value
    }

    static func stringAttribute(_ element: AXUIElement, _ attribute: String) -> String? {
        if let text = copyAttribute(element, attribute) as? String {
            return text
        }
        if let attributed = copyAttribute(element, attribute) as? NSAttributedString {
            return attributed.string
        }
        return nil
    }

    static func children(of element: AXUIElement) -> [AXUIElement] {
        axElementArray(from: copyAttribute(element, kAXChildrenAttribute as String))
    }

    static func role(of element: AXUIElement) -> String {
        stringAttribute(element, kAXRoleAttribute as String) ?? ""
    }

    static func title(of element: AXUIElement) -> String {
        stringAttribute(element, kAXTitleAttribute as String) ?? ""
    }

    static func windows(of pid: pid_t) -> [AXUIElement] {
        let app = AXUIElementCreateApplication(pid)
        return axElementArray(from: copyAttribute(app, kAXWindowsAttribute as String))
    }

    static func frame(of element: AXUIElement) -> CGRect? {
        guard
            let positionValue = copyAttribute(element, kAXPositionAttribute as String),
            let sizeValue = copyAttribute(element, kAXSizeAttribute as String),
            let positionAX = typedAXValue(positionValue),
            let sizeAX = typedAXValue(sizeValue)
        else {
            return nil
        }

        var position = CGPoint.zero
        var size = CGSize.zero
        guard
            AXValueGetValue(positionAX, .cgPoint, &position),
            AXValueGetValue(sizeAX, .cgSize, &size)
        else {
            return nil
        }
        return CGRect(origin: position, size: size)
    }

    /// CoreFoundation 类型不能靠 `as? AXValue` 做运行时判断；先比较 CFTypeID。
    static func typedAXValue(_ value: AnyObject) -> AXValue? {
        let cfValue = value as CFTypeRef
        guard CFGetTypeID(cfValue) == AXValueGetTypeID() else {
            return nil
        }
        return unsafeBitCast(cfValue, to: AXValue.self)
    }

    static func typedAXUIElement(_ value: AnyObject) -> AXUIElement? {
        let cfValue = value as CFTypeRef
        guard CFGetTypeID(cfValue) == AXUIElementGetTypeID() else {
            return nil
        }
        return unsafeBitCast(cfValue, to: AXUIElement.self)
    }

    static func axElementArray(from value: AnyObject?) -> [AXUIElement] {
        guard let array = value as? [AnyObject] else { return [] }
        return array.compactMap(typedAXUIElement)
    }

    static func setPosition(_ window: AXUIElement, _ point: CGPoint) -> Bool {
        var mutable = point
        guard let value = AXValueCreate(.cgPoint, &mutable) else { return false }
        return AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, value) == .success
    }

    static func setSize(_ window: AXUIElement, _ size: CGSize) -> Bool {
        var mutable = size
        guard let value = AXValueCreate(.cgSize, &mutable) else { return false }
        return AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, value) == .success
    }

    static func setMinimized(_ window: AXUIElement, _ minimized: Bool) {
        let value: CFBoolean = minimized ? kCFBooleanTrue : kCFBooleanFalse
        AXUIElementSetAttributeValue(window, kAXMinimizedAttribute as CFString, value)
    }

    static func raise(_ window: AXUIElement) {
        AXUIElementPerformAction(window, kAXRaiseAction as CFString)
    }

    static func setValue(_ element: AXUIElement, _ text: String) -> Bool {
        AXUIElementSetAttributeValue(element, kAXValueAttribute as CFString, text as CFTypeRef) == .success
    }

    static func press(_ element: AXUIElement) -> Bool {
        AXUIElementPerformAction(element, kAXPressAction as CFString) == .success
    }

    static func walk(
        _ element: AXUIElement,
        depth: Int = 0,
        maxDepth: Int = 80,
        remaining: UnsafeMutablePointer<Int>? = nil,
        visit: (AXUIElement) -> Void
    ) {
        if depth > maxDepth { return }
        if let remaining {
            if remaining.pointee <= 0 { return }
            remaining.pointee -= 1
        }
        visit(element)
        for child in children(of: element) {
            walk(child, depth: depth + 1, maxDepth: maxDepth, remaining: remaining, visit: visit)
        }
    }

    static func collectVisibleText(_ root: AXUIElement) -> String {
        var lines: [String] = []
        var seen = Set<String>()
        var remaining = 20000
        walk(root, remaining: &remaining) { element in
            let pieces = [
                stringAttribute(element, kAXValueAttribute as String),
                stringAttribute(element, kAXTitleAttribute as String),
                stringAttribute(element, kAXDescriptionAttribute as String)
            ]
            for piece in pieces {
                guard let piece else { continue }
                let trimmed = piece.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.isEmpty { continue }
                if seen.contains(trimmed) { continue }
                seen.insert(trimmed)
                lines.append(trimmed)
            }
        }
        return lines.joined(separator: "\n")
    }

    static func findComposer(in window: AXUIElement) -> AXUIElement? {
        let webAreas = collectRole("AXWebArea", in: window)
        var candidates: [ComposerCandidate] = []
        if !webAreas.isEmpty {
            for area in webAreas {
                candidates.append(contentsOf: composerCandidates(in: area))
            }
        }
        if candidates.isEmpty {
            candidates = composerCandidates(in: window)
        }

        let writableWide = candidates.filter { !$0.readOnly && $0.frame.width > 100 }
        let writable = candidates.filter { !$0.readOnly }
        let pool = !writableWide.isEmpty ? writableWide : (!writable.isEmpty ? writable : candidates)
        return pool.max(by: { $0.frame.origin.y < $1.frame.origin.y })?.element
    }

    static func readComposerValue(_ composer: AXUIElement) -> String {
        let primary = stringAttribute(composer, kAXValueAttribute as String) ?? ""
        if !primary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return primary
        }
        return ComposerText.resolvedText(
            primary: primary,
            childStaticTexts: collectStaticTexts(in: composer)
        )
    }

    static func isValueSettable(_ element: AXUIElement) -> Bool {
        var settable: DarwinBoolean = false
        let result = AXUIElementIsAttributeSettable(element, kAXValueAttribute as CFString, &settable)
        return result == .success && settable.boolValue
    }

    private struct ComposerCandidate {
        var element: AXUIElement
        var frame: CGRect
        var readOnly: Bool
    }

    private static func collectRole(_ roleName: String, in root: AXUIElement) -> [AXUIElement] {
        var matches: [AXUIElement] = []
        var remaining = 20000
        walk(root, remaining: &remaining) { element in
            if role(of: element) == roleName {
                matches.append(element)
            }
        }
        return matches
    }

    private static func composerCandidates(in root: AXUIElement) -> [ComposerCandidate] {
        var candidates: [ComposerCandidate] = []
        var remaining = 20000
        walk(root, remaining: &remaining) { element in
            guard isComposerCandidate(element) else { return }
            let elementFrame = frame(of: element) ?? .zero
            candidates.append(
                ComposerCandidate(
                    element: element,
                    frame: elementFrame,
                    readOnly: !isValueSettable(element)
                )
            )
        }
        return candidates
    }

    private static func isComposerCandidate(_ element: AXUIElement) -> Bool {
        let roleName = role(of: element)
        let subrole = (stringAttribute(element, kAXSubroleAttribute as String) ?? "").lowercased()
        let roleDescription = (stringAttribute(element, kAXRoleDescriptionAttribute as String) ?? "").lowercased()
        let settable = isValueSettable(element)

        let classicTextRole =
            roleName == (kAXTextAreaRole as String) ||
            roleName == (kAXTextFieldRole as String)
        let groupRole = roleName == (kAXGroupRole as String)
        let editableHint =
            roleDescription.contains("text entry") ||
            roleDescription.contains("text field") ||
            roleDescription.contains("edit") ||
            roleDescription.contains("输入") ||
            roleDescription.contains("文本") ||
            subrole.contains("contenteditable") ||
            subrole.contains("search")

        if classicTextRole {
            return true
        }
        if settable && (groupRole || editableHint) {
            return true
        }
        return editableHint && settable
    }

    private static func collectStaticTexts(in root: AXUIElement) -> [String] {
        var texts: [String] = []
        var remaining = 4000
        walk(root, remaining: &remaining) { element in
            guard role(of: element) == (kAXStaticTextRole as String) else { return }
            if let value = stringAttribute(element, kAXValueAttribute as String) {
                texts.append(value)
            } else if let title = stringAttribute(element, kAXTitleAttribute as String) {
                texts.append(title)
            }
        }
        return texts
    }

    static func findSendButton(in window: AXUIElement) -> AXUIElement? {
        let keywords = ["send", "发送", "submit", "提交", "arrow.up"]
        var match: AXUIElement?
        var remaining = 20000
        walk(window, remaining: &remaining) { element in
            guard match == nil else { return }
            let role = role(of: element)
            guard role == (kAXButtonRole as String) else { return }
            let haystack = [
                title(of: element),
                stringAttribute(element, kAXDescriptionAttribute as String) ?? "",
                stringAttribute(element, kAXHelpAttribute as String) ?? ""
            ]
            .joined(separator: " ")
            .lowercased()
            if keywords.contains(where: { haystack.contains($0) }) {
                match = element
            }
        }
        return match
    }
}
#endif
