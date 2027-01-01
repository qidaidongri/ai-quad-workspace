#if os(macOS)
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

    static func walk(_ element: AXUIElement, depth: Int = 0, visit: (AXUIElement) -> Void) {
        if depth > 45 { return }
        visit(element)
        for child in children(of: element) {
            walk(child, depth: depth + 1, visit: visit)
        }
    }

    static func collectVisibleText(_ root: AXUIElement) -> String {
        var lines: [String] = []
        var seen = Set<String>()
        walk(root) { element in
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
        var candidates: [(AXUIElement, CGRect)] = []
        walk(window) { element in
            let role = role(of: element)
            if role == (kAXTextAreaRole as String) || role == (kAXTextFieldRole as String) {
                if let frame = frame(of: element), frame.width > 40, frame.height > 16 {
                    candidates.append((element, frame))
                } else {
                    candidates.append((element, .zero))
                }
            }
        }
        return candidates.max(by: { $0.1.origin.y < $1.1.origin.y })?.0
    }

    static func findSendButton(in window: AXUIElement) -> AXUIElement? {
        let keywords = ["send", "发送", "submit", "提交", "arrow.up"]
        var match: AXUIElement?
        walk(window) { element in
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
