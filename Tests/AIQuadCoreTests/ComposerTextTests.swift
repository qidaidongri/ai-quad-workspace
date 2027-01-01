import XCTest
@testable import AIQuadCore

final class ComposerTextTests: XCTestCase {
    func testPrefersPrimaryValueWhenPresent() {
        let text = ComposerText.resolvedText(
            primary: "主输入框文字",
            childStaticTexts: ["子节点文字"]
        )
        XCTAssertEqual(text, "主输入框文字")
    }

    func testFallsBackToChildStaticTextWhenPrimaryEmpty() {
        let text = ComposerText.resolvedText(
            primary: "   ",
            childStaticTexts: ["第一段", "第二段", "第一段"]
        )
        XCTAssertEqual(text, "第一段\n第二段")
    }

    func testEmptyPrimaryAndChildrenStayEmpty() {
        let text = ComposerText.resolvedText(primary: "", childStaticTexts: ["  ", ""])
        XCTAssertEqual(text, "")
    }
}
