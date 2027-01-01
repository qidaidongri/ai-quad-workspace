#if os(macOS)
import AIQuadCore
import ApplicationServices
import Foundation

struct WindowAligner {
    private let launcher = AppLauncher()

    func mainWindow(for app: DesktopAppID) -> AXUIElement? {
        guard let pid = launcher.processIdentifier(for: app) else { return nil }
        let windows = AXHelpers.windows(of: pid)
        return windows.first { window in
            let role = AXHelpers.role(of: window)
            return role == (kAXWindowRole as String) || role.isEmpty
        } ?? windows.first
    }

    func align(app: DesktopAppID, to rect: Rect) -> IOOutcome {
        guard launcher.processIdentifier(for: app) != nil else {
            return .failed("进程未运行，无法对齐。")
        }
        guard let window = mainWindow(for: app) else {
            return .failed("没有读到窗口，请确认应用已打开后再重新对齐。")
        }

        AXHelpers.setMinimized(window, false)
        let origin = CGPoint(x: CGFloat(rect.x), y: CGFloat(rect.y))
        let size = CGSize(width: CGFloat(rect.width), height: CGFloat(rect.height))
        let moved = AXHelpers.setPosition(window, origin)
        let resized = AXHelpers.setSize(window, size)
        AXHelpers.raise(window)

        guard let frame = AXHelpers.frame(of: window) else {
            return .unconfirmed("已尝试对齐，但读不回窗口位置。")
        }

        let closeEnough =
            abs(Double(frame.origin.x) - Double(origin.x)) < 24 &&
            abs(Double(frame.origin.y) - Double(origin.y)) < 24 &&
            abs(Double(frame.size.width) - Double(size.width)) < 48 &&
            abs(Double(frame.size.height) - Double(size.height)) < 48

        if moved && resized && closeEnough {
            return .confirmed("已对齐到分区")
        }
        return .unconfirmed("已尝试对齐，但窗口位置与目标分区不一致。可再点「重新对齐」。")
    }

    func park(app: DesktopAppID, index: Int) -> IOOutcome {
        guard let window = mainWindow(for: app) else {
            return .failed("对比前没有读到窗口，未能挪开。")
        }
        let current = AXHelpers.frame(of: window) ?? CGRect(x: 0, y: 0, width: 800, height: 600)
        let parked = LayoutGeometry.parkedFrame(
            index: index,
            original: Rect(
                x: Double(current.origin.x),
                y: Double(current.origin.y),
                width: Double(current.width),
                height: Double(current.height)
            )
        )
        let moved = AXHelpers.setPosition(window, CGPoint(x: CGFloat(parked.x), y: CGFloat(parked.y)))
        if moved {
            return .confirmed("已挪开，便于对比页查看")
        }
        AXHelpers.setMinimized(window, true)
        return .unconfirmed("未能挪到屏幕外，已尝试最小化。")
    }
}
#endif
