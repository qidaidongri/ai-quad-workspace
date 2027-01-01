#if os(macOS)
import AppKit
import AIQuadCore
import Foundation

enum ScreenGeometry {
    static func currentSplitFrames() -> SplitFrames {
        LayoutGeometry.leftConsoleRightStage(screen: currentScreenRect())
    }

    static func currentScreenRect() -> Rect {
        let visible = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let screenHeight = Double(NSScreen.main?.frame.height ?? visible.height)
        // AppKit 原点在左下，辅助功能摆窗按左上计算。
        let topLeftY = screenHeight - Double(visible.origin.y) - Double(visible.height)
        return Rect(
            x: Double(visible.origin.x),
            y: topLeftY,
            width: Double(visible.width),
            height: Double(visible.height)
        )
    }

    static func cocoaRect(fromTopLeft rect: Rect) -> NSRect {
        let fallbackHeight = CGFloat(rect.height)
        let screenHeight = Double(NSScreen.main?.frame.height ?? fallbackHeight)
        let y = screenHeight - rect.y - rect.height
        return NSRect(
            x: CGFloat(rect.x),
            y: CGFloat(y),
            width: CGFloat(rect.width),
            height: CGFloat(rect.height)
        )
    }

    static func placeControlWindow(_ rect: Rect) {
        guard let window = NSApplication.shared.windows.first(where: { $0.isVisible }) ?? NSApplication.shared.windows.first else {
            return
        }
        window.setFrame(cocoaRect(fromTopLeft: rect), display: true)
        window.makeKeyAndOrderFront(nil)
    }

    static func placeComparisonWindow() {
        guard let screen = NSScreen.main else { return }
        guard let window = NSApplication.shared.windows.first(where: { $0.isVisible }) ?? NSApplication.shared.windows.first else {
            return
        }
        window.setFrame(screen.visibleFrame, display: true)
        window.makeKeyAndOrderFront(nil)
    }
}
#endif
