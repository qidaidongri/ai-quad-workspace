import XCTest
@testable import AIQuadCore

final class ComparisonStateTests: XCTestCase {
    func testStartsInSplitLayoutOnGemini() {
        let session = WorkspaceSession()
        XCTAssertEqual(session.mode, .split)
        XCTAssertEqual(session.activeTab, .desktop(.gemini))
        XCTAssertEqual(session.focusedApp, .gemini)
    }

    func testSelectDesktopTabSwitchesRightStageTarget() {
        var session = WorkspaceSession()
        session = WorkspaceReducer.reduce(session, event: .selectDesktopTab(.chatGPT))
        XCTAssertEqual(session.mode, .split)
        XCTAssertEqual(session.activeTab, .desktop(.chatGPT))
        XCTAssertEqual(session.focusedApp, .chatGPT)
    }

    func testSelectComparisonTabOpensComparison() {
        let session = WorkspaceSession()
        let next = WorkspaceReducer.reduce(session, event: .selectComparisonTab)
        XCTAssertEqual(next.mode, .comparison)
        XCTAssertEqual(next.activeTab, .comparison)
        XCTAssertNil(next.lastError)
    }

    func testReturnToSplitRestoresLastDesktopTab() {
        var session = WorkspaceSession()
        session = WorkspaceReducer.reduce(session, event: .selectDesktopTab(.grokBot))
        session = WorkspaceReducer.reduce(session, event: .selectComparisonTab)
        session = WorkspaceReducer.reduce(session, event: .requestReturnToSplit)
        XCTAssertEqual(session.mode, .split)
        XCTAssertEqual(session.activeTab, .desktop(.grokBot))
        XCTAssertEqual(session.focusedApp, .grokBot)
    }

    func testCrossValidationFollowsComparison() {
        var session = WorkspaceSession()
        session = WorkspaceReducer.reduce(session, event: .selectComparisonTab)
        session = WorkspaceReducer.reduce(session, event: .requestCrossValidation)
        XCTAssertEqual(session.mode, .crossValidation)

        session = WorkspaceReducer.reduce(session, event: .requestBackToComparison)
        XCTAssertEqual(session.mode, .comparison)
        XCTAssertEqual(session.activeTab, .comparison)
    }

    func testCannotJumpFromSplitDirectlyToCrossValidation() {
        let session = WorkspaceSession()
        let next = WorkspaceReducer.reduce(session, event: .requestCrossValidation)
        XCTAssertEqual(next.mode, .split)
        XCTAssertNotNil(next.lastError)
    }

    func testSelectingDesktopTabLeavesComparison() {
        var session = WorkspaceSession()
        session = WorkspaceReducer.reduce(session, event: .selectComparisonTab)
        session = WorkspaceReducer.reduce(session, event: .selectDesktopTab(.gemini))
        XCTAssertEqual(session.mode, .split)
        XCTAssertEqual(session.activeTab, .desktop(.gemini))
    }

    func testHighlightReplyColumnDoesNotLeaveComparison() {
        var session = WorkspaceSession()
        session = WorkspaceReducer.reduce(session, event: .selectComparisonTab)
        session = WorkspaceReducer.reduce(session, event: .highlightReplyColumn(.grokBot))
        XCTAssertEqual(session.mode, .comparison)
        XCTAssertEqual(session.focusedApp, .grokBot)
        XCTAssertEqual(session.activeTab, .comparison)
    }
}
