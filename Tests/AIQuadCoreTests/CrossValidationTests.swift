import XCTest
@testable import AIQuadCore

final class CrossValidationTests: XCTestCase {
    private let replies: [DesktopAppID: String] = [
        .gemini: "Gemini 的结论",
        .chatGPT: "ChatGPT 的结论",
        .grokBot: "Grok Bot 的结论"
    ]

    func testAnonymousTemplateUsesABCAndHidesBotNames() {
        let draft = CrossValidationDraft(
            originalPrompt: "哪一个更稳妥？",
            replies: replies,
            anonymous: true,
            target: .gemini
        )
        let text = CrossValidationTemplate.render(draft)

        XCTAssertTrue(text.contains("回答 A："))
        XCTAssertTrue(text.contains("回答 B："))
        XCTAssertTrue(text.contains("回答 C："))
        XCTAssertTrue(text.contains("Gemini 的结论"))
        XCTAssertFalse(text.contains("回答 A（Gemini）"))
        XCTAssertFalse(text.contains("回答 B（ChatGPT）"))
        XCTAssertFalse(text.contains("回答 C（Grok Bot）"))
        XCTAssertFalse(CrossValidationTemplate.heading(for: .gemini, anonymous: true).contains("Gemini"))
        XCTAssertFalse(CrossValidationTemplate.heading(for: .chatGPT, anonymous: true).contains("ChatGPT"))
        XCTAssertFalse(CrossValidationTemplate.heading(for: .grokBot, anonymous: true).contains("Grok Bot"))
    }

    func testNamedTemplateKeepsABCAndShowsBotNames() {
        let draft = CrossValidationDraft(
            originalPrompt: "哪一个更稳妥？",
            replies: replies,
            anonymous: false,
            target: .chatGPT
        )
        let text = CrossValidationTemplate.render(draft)

        XCTAssertTrue(text.contains("回答 A（Gemini）："))
        XCTAssertTrue(text.contains("回答 B（ChatGPT）："))
        XCTAssertTrue(text.contains("回答 C（Grok Bot）："))
    }

    func testMissingReplyIsMarkedUnreadInsteadOfInvented() {
        let draft = CrossValidationDraft(
            originalPrompt: "问题",
            replies: [.gemini: "只有 A"],
            anonymous: true,
            target: .grokBot
        )
        let text = CrossValidationTemplate.render(draft)
        XCTAssertTrue(text.contains("只有 A"))
        XCTAssertTrue(text.contains("（未能读取到这一轮回复）"))
        XCTAssertEqual(text.components(separatedBy: "（未能读取到这一轮回复）").count - 1, 2)
    }

    func testCannotSendWithoutTarget() {
        let draft = CrossValidationDraft(
            originalPrompt: "问题",
            replies: replies,
            anonymous: true,
            target: nil
        )
        XCTAssertFalse(CrossValidationTemplate.canSend(draft))
    }
}
