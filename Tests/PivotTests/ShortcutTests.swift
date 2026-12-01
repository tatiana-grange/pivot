import XCTest
@testable import Pivot

final class ShortcutTests: XCTestCase {
    func testDigitsSelectTheMatchingBrowser() {
        XCTAssertEqual(Shortcut.browserIndex(for: "1", count: 1), 0)
        XCTAssertEqual(Shortcut.browserIndex(for: "9", count: 9), 8)
        XCTAssertEqual(Shortcut.browserIndex(for: "9", count: 10), 8)
    }

    func testDigitsBeyondTheListAreIgnored() {
        XCTAssertNil(Shortcut.browserIndex(for: "2", count: 1))
        XCTAssertNil(Shortcut.browserIndex(for: "1", count: 0))
    }

    func testZeroAndOtherKeysAreIgnored() {
        XCTAssertNil(Shortcut.browserIndex(for: "0", count: 10))
        XCTAssertNil(Shortcut.browserIndex(for: "a", count: 10))
        XCTAssertNil(Shortcut.browserIndex(for: nil, count: 10))
    }
}
