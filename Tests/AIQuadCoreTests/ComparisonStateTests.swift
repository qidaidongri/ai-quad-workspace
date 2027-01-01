import XCTest
@testable import AIQuadCore

final class ComparisonStateTests: XCTestCase {
    func testStartsInQuadLayout() {
        let session = WorkspaceSession()
        XCTAssertEqual(session.mode, .quad)
        XCTAssertEqual(session.selectedTab, .gemini)
    }

    func testOpenComparisonWhenReplyExists() {
        let session = WorkspaceSession()
        let next = WorkspaceReducer.reduce(session, event: .requestComparison(hasReadableReply: true))
        XCTAssertEqual(next.mode, .comparison)
        XCTAssertNil(next.lastError)
    }

    func testOpenComparisonWithoutReplyStaysInQuad() {
        let session = WorkspaceSession()
        let next = WorkspaceReducer.reduce(session, event: .requestComparison(hasReadableReply: false))
        XCTAssertEqual(next.mode, .quad)
        XCTAssertNotNil(next.lastError)
    }

    func testReturnToQuadFromComparison() {
        var session = WorkspaceSession(mode: .comparison)
        session = WorkspaceReducer.reduce(session, event: .requestReturnToQuad)
        XCTAssertEqual(session.mode, .quad)
    }

    func testCrossValidationFollowsComparison() {
        var session = WorkspaceSession(mode: .comparison)
        session = WorkspaceReducer.reduce(session, event: .requestCrossValidation)
        XCTAssertEqual(session.mode, .crossValidation)

        session = WorkspaceReducer.reduce(session, event: .requestBackToComparison)
        XCTAssertEqual(session.mode, .comparison)
    }

    func testCannotJumpFromQuadDirectlyToCrossValidation() {
        let session = WorkspaceSession()
        let next = WorkspaceReducer.reduce(session, event: .requestCrossValidation)
        XCTAssertEqual(next.mode, .quad)
        XCTAssertNotNil(next.lastError)
    }

    func testTabSelectionDoesNotLeaveComparison() {
        var session = WorkspaceSession(mode: .comparison, selectedTab: .gemini)
        session = WorkspaceReducer.reduce(session, event: .selectTab(.grokBot))
        XCTAssertEqual(session.mode, .comparison)
        XCTAssertEqual(session.selectedTab, .grokBot)
    }

    func testReturnToQuadFromCrossValidation() {
        var session = WorkspaceSession(mode: .crossValidation)
        session = WorkspaceReducer.reduce(session, event: .requestReturnToQuad)
        XCTAssertEqual(session.mode, .quad)
    }
}
