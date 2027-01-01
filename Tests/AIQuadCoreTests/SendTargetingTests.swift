import XCTest
@testable import AIQuadCore

final class SendTargetingTests: XCTestCase {
    func testNoSelectionSendsNowhereAndLeavesAllUntouched() {
        let selection = SendSelection(gemini: false, chatGPT: false, grokBot: false)
        XCTAssertEqual(SendTargeting.appsToSend(selection), [])
        XCTAssertEqual(SendTargeting.appsToLeaveUntouched(selection), DesktopAppID.allCases)
        XCTAssertFalse(selection.hasAnySelection)
        XCTAssertFalse(SendTargeting.canSend(prompt: "同一段话", selection: selection))
    }

    func testOnlyCheckedWindowsAreSendTargets() {
        let selection = SendSelection(gemini: true, chatGPT: false, grokBot: true)
        XCTAssertEqual(SendTargeting.appsToSend(selection), [.gemini, .grokBot])
        XCTAssertEqual(SendTargeting.appsToLeaveUntouched(selection), [.chatGPT])
        XCTAssertTrue(SendTargeting.canSend(prompt: "请比较两种方案", selection: selection))
    }

    func testUncheckedChatGPTIsNeverIncluded() {
        var selection = SendSelection()
        selection.setSelected(.chatGPT, false)
        XCTAssertFalse(SendTargeting.appsToSend(selection).contains(.chatGPT))
        XCTAssertEqual(SendTargeting.appsToLeaveUntouched(selection), [.chatGPT])
    }

    func testEmptyPromptCannotSendEvenIfAllChecked() {
        let selection = SendSelection(gemini: true, chatGPT: true, grokBot: true)
        XCTAssertFalse(SendTargeting.canSend(prompt: "   \n", selection: selection))
    }

    func testBundleIdentifiersMatchDesktopApps() {
        XCTAssertEqual(DesktopAppID.gemini.bundleIdentifier, "com.google.GeminiMacOS")
        XCTAssertEqual(DesktopAppID.chatGPT.bundleIdentifier, "com.openai.codex")
        XCTAssertEqual(DesktopAppID.grokBot.bundleIdentifier, "com.anysphere.sand")
    }
}
