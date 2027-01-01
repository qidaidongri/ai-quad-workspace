import XCTest
@testable import AIQuadCore

final class ReplyExtractionTests: XCTestCase {
    func testExtractsTextAfterLatestPrompt() {
        let result = ReplyExtraction.extractLatestRound(
            before: "旧对话",
            after: "旧对话\n请总结三点\n这是最新回复",
            prompt: "请总结三点"
        )
        XCTAssertEqual(result, .extracted("这是最新回复"))
    }

    func testUnchangedWindowIsUncertain() {
        let result = ReplyExtraction.extractLatestRound(
            before: "同样的文字",
            after: "同样的文字",
            prompt: "新问题"
        )
        guard case .uncertain = result else {
            return XCTFail("文字没变时不能假装已经读到新回复")
        }
    }

    func testEmptyAfterTextIsUnreadable() {
        let result = ReplyExtraction.extractLatestRound(
            before: "之前",
            after: "   ",
            prompt: "问题"
        )
        guard case .unreadable = result else {
            return XCTFail("空文字应标为未能读取")
        }
    }
}
