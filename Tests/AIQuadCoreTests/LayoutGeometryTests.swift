import XCTest
@testable import AIQuadCore

final class LayoutGeometryTests: XCTestCase {
    func testLeftConsoleAndRightStageSplitWideScreen() {
        let screen = Rect(x: 0, y: 24, width: 1440, height: 876)
        let frames = LayoutGeometry.leftConsoleRightStage(screen: screen, gap: 8)

        XCTAssertEqual(frames.control.x, 8)
        XCTAssertEqual(frames.stage.x, frames.control.x + frames.control.width + 8)
        XCTAssertEqual(frames.control.y, frames.stage.y)
        XCTAssertEqual(frames.control.height, frames.stage.height)
        XCTAssertGreaterThanOrEqual(frames.control.width, 360)
        XCTAssertGreaterThan(frames.stage.width, frames.control.width)

        let usable = screen.width - 24
        let ratio = frames.control.width / usable
        XCTAssertGreaterThanOrEqual(ratio, 0.28)
        XCTAssertLessThanOrEqual(ratio, 0.32)
        XCTAssertLessThanOrEqual(frames.stage.x + frames.stage.width, screen.x + screen.width)
        XCTAssertLessThanOrEqual(frames.control.y + frames.control.height, screen.y + screen.height)
    }

    func testNarrowScreenKeepsMinimumConsoleWidth() {
        let screen = Rect(x: 0, y: 24, width: 1100, height: 800)
        let frames = LayoutGeometry.leftConsoleRightStage(screen: screen, gap: 8)
        XCTAssertEqual(frames.control.width, 360)
        XCTAssertEqual(frames.stage.x, frames.control.x + frames.control.width + 8)
        XCTAssertGreaterThan(frames.stage.width, 400)
    }

    func testParkedFrameMovesOffTheLeftEdge() {
        let original = Rect(x: 100, y: 40, width: 500, height: 400)
        let parked = LayoutGeometry.parkedFrame(index: 1, original: original)
        XCTAssertLessThan(parked.x + parked.width, 0)
    }
}
