import XCTest
@testable import AIQuadCore

final class LayoutGeometryTests: XCTestCase {
    func testFourPanesDoNotOverlapAndStayInsideScreen() {
        let screen = Rect(x: 0, y: 24, width: 1440, height: 876)
        let frames = LayoutGeometry.fourPane(screen: screen, gap: 8)

        XCTAssertEqual(frames.control.x, 8)
        XCTAssertEqual(frames.gemini.x, frames.control.x + frames.control.width + 8)
        XCTAssertEqual(frames.chatGPT.y, frames.control.y + frames.control.height + 8)
        XCTAssertEqual(frames.grokBot.x, frames.gemini.x)
        XCTAssertEqual(frames.frame(for: .gemini), frames.gemini)
        XCTAssertLessThanOrEqual(frames.grokBot.x + frames.grokBot.width, screen.x + screen.width)
        XCTAssertLessThanOrEqual(frames.grokBot.y + frames.grokBot.height, screen.y + screen.height)
    }

    func testParkedFrameMovesOffTheLeftEdge() {
        let original = Rect(x: 100, y: 40, width: 500, height: 400)
        let parked = LayoutGeometry.parkedFrame(index: 1, original: original)
        XCTAssertLessThan(parked.x + parked.width, 0)
    }
}
