import Foundation

public struct Rect: Equatable, Sendable {
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
}

public struct SplitFrames: Equatable, Sendable {
    public var control: Rect
    public var stage: Rect

    public init(control: Rect, stage: Rect) {
        self.control = control
        self.stage = stage
    }
}

/// 默认布局：左侧控制台 + 右侧单一大区。
/// 坐标系按屏幕可见区域、原点在左上计算，供辅助功能摆窗使用。
public enum LayoutGeometry: Sendable {
    public static let minConsoleWidth: Double = 360
    public static let preferredConsoleRatio: Double = 0.30
    public static let minConsoleRatio: Double = 0.28
    public static let maxConsoleRatio: Double = 0.32

    public static func leftConsoleRightStage(
        screen: Rect,
        gap: Double = 8
    ) -> SplitFrames {
        let innerWidth = max(screen.width - gap * 3, 0)
        let innerHeight = max(screen.height - gap * 2, 0)
        let ratioWidth = innerWidth * preferredConsoleRatio
        let minByRatio = innerWidth * minConsoleRatio
        let maxByRatio = innerWidth * maxConsoleRatio

        var consoleWidth = min(max(ratioWidth, minByRatio), maxByRatio)
        if consoleWidth < minConsoleWidth, innerWidth >= minConsoleWidth + 400 {
            consoleWidth = minConsoleWidth
        }
        consoleWidth = min(consoleWidth, innerWidth)
        let stageWidth = max(innerWidth - consoleWidth, 0)

        let left = screen.x + gap
        let top = screen.y + gap
        let stageX = left + consoleWidth + gap

        return SplitFrames(
            control: Rect(x: left, y: top, width: consoleWidth, height: innerHeight),
            stage: Rect(x: stageX, y: top, width: stageWidth, height: innerHeight)
        )
    }

    /// 对比页或切换标签时，把暂不显示的独立窗口先挪到屏幕左侧之外。
    public static func parkedFrame(index: Int, original: Rect) -> Rect {
        Rect(
            x: -original.width - 80 - Double(index) * 24,
            y: original.y,
            width: original.width,
            height: original.height
        )
    }
}
