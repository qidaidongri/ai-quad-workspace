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

public struct QuadFrames: Equatable, Sendable {
    public var control: Rect
    public var gemini: Rect
    public var chatGPT: Rect
    public var grokBot: Rect

    public init(control: Rect, gemini: Rect, chatGPT: Rect, grokBot: Rect) {
        self.control = control
        self.gemini = gemini
        self.chatGPT = chatGPT
        self.grokBot = grokBot
    }

    public func frame(for app: DesktopAppID) -> Rect {
        switch app {
        case .gemini: return gemini
        case .chatGPT: return chatGPT
        case .grokBot: return grokBot
        }
    }
}

/// 四分区几何：左上本工具，右上 Gemini，左下 ChatGPT，右下 Grok Bot。
/// 坐标系按屏幕可见区域、原点在左上计算，供辅助功能摆窗使用。
public enum LayoutGeometry: Sendable {
    public static func fourPane(
        screen: Rect,
        gap: Double = 8
    ) -> QuadFrames {
        let innerWidth = max(screen.width - gap * 3, 0)
        let innerHeight = max(screen.height - gap * 3, 0)
        let cellWidth = innerWidth / 2
        let cellHeight = innerHeight / 2

        let left = screen.x + gap
        let right = screen.x + gap * 2 + cellWidth
        let top = screen.y + gap
        let bottom = screen.y + gap * 2 + cellHeight

        return QuadFrames(
            control: Rect(x: left, y: top, width: cellWidth, height: cellHeight),
            gemini: Rect(x: right, y: top, width: cellWidth, height: cellHeight),
            chatGPT: Rect(x: left, y: bottom, width: cellWidth, height: cellHeight),
            grokBot: Rect(x: right, y: bottom, width: cellWidth, height: cellHeight)
        )
    }

    /// 对比页盖住三个独立窗口时，把它们先挪到屏幕左侧之外。
    public static func parkedFrame(index: Int, original: Rect) -> Rect {
        Rect(
            x: -original.width - 80 - Double(index) * 24,
            y: original.y,
            width: original.width,
            height: original.height
        )
    }
}
