import AppKit
import XCTest
@testable import PromptReverse

final class TextInputKeyCommandTests: XCTestCase {
    func testPlainDeleteRoutesToTextInput() {
        XCTAssertEqual(TextInputKeyCommand(keyCode: 51, modifierFlags: []), .delete)
    }

    func testForwardDeleteRoutesToTextInput() {
        XCTAssertEqual(TextInputKeyCommand(keyCode: 117, modifierFlags: []), .delete)
    }

    func testCommandDeleteRoutesToTextInput() {
        XCTAssertEqual(TextInputKeyCommand(keyCode: 51, modifierFlags: [.command]), .delete)
    }

    func testCommandPasteRoutesToTextInput() {
        XCTAssertEqual(TextInputKeyCommand(keyCode: 9, modifierFlags: [.command]), .paste)
    }

    func testCommandCopyRoutesToTextInput() {
        XCTAssertEqual(TextInputKeyCommand(keyCode: 8, modifierFlags: [.command]), .copy)
    }

    func testCommandCutRoutesToTextInput() {
        XCTAssertEqual(TextInputKeyCommand(keyCode: 7, modifierFlags: [.command]), .cut)
    }

    func testCommandSelectAllRoutesToTextInput() {
        XCTAssertEqual(TextInputKeyCommand(keyCode: 0, modifierFlags: [.command]), .selectAll)
    }

    func testUnrelatedKeyDoesNotRouteToTextInput() {
        XCTAssertNil(TextInputKeyCommand(keyCode: 11, modifierFlags: []))
    }
}
