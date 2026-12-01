import XCTest
@testable import Pivot

final class RoutingTests: XCTestCase {
    private let safari = Browser.fixture("com.apple.Safari", "Safari")

    func testOpensTheDefaultBrowserDirectly() {
        XCTAssertEqual(Routing.route(askRequested: false, defaultBrowser: safari), .open(safari))
    }

    func testAsksWhenCommandIsHeld() {
        XCTAssertEqual(Routing.route(askRequested: true, defaultBrowser: safari), .ask)
    }

    func testAsksWithoutADefaultBrowser() {
        XCTAssertEqual(Routing.route(askRequested: false, defaultBrowser: nil), .ask)
    }
}
