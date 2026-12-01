import XCTest
@testable import Pivot

final class PlacementTests: XCTestCase {
    private let margin = Placement.margin
    private let main = ScreenArea(
        frame: NSRect(x: 0, y: 0, width: 1000, height: 800),
        visibleFrame: NSRect(x: 0, y: 0, width: 1000, height: 780)
    )
    private let left = ScreenArea(
        frame: NSRect(x: -1200, y: -100, width: 1200, height: 900),
        visibleFrame: NSRect(x: -1200, y: -100, width: 1200, height: 900)
    )
    private let size = NSSize(width: 200, height: 100)

    func testCentersOnTheCursor() {
        let frame = Placement.frame(size: size, mouse: NSPoint(x: 500, y: 400), screens: [main])

        XCTAssertEqual(frame, NSRect(x: 400, y: 350, width: 200, height: 100))
    }

    func testStaysInsideTheVisibleFrameNearACorner() {
        let frame = Placement.frame(size: size, mouse: NSPoint(x: 995, y: 775), screens: [main])

        XCTAssertEqual(frame, NSRect(x: 1000 - margin - 200, y: 780 - margin - 100, width: 200, height: 100))
    }

    func testUsesTheScreenUnderTheCursor() {
        let frame = Placement.frame(size: size, mouse: NSPoint(x: -1195, y: -95), screens: [main, left])

        XCTAssertEqual(frame, NSRect(x: -1200 + margin, y: -100 + margin, width: 200, height: 100))
    }

    func testFallsBackToTheFirstScreenWhenTheCursorIsOffScreen() {
        let frame = Placement.frame(size: size, mouse: NSPoint(x: 5000, y: 5000), screens: [main, left])

        XCTAssertEqual(frame, NSRect(x: 1000 - margin - 200, y: 780 - margin - 100, width: 200, height: 100))
    }

    func testCentersWithoutBoundsWhenThereIsNoScreen() {
        let frame = Placement.frame(size: size, mouse: NSPoint(x: 500, y: 400), screens: [])

        XCTAssertEqual(frame, NSRect(x: 400, y: 350, width: 200, height: 100))
    }

    func testShrinksAWindowWiderThanTheScreen() {
        let frame = Placement.frame(size: NSSize(width: 1500, height: 100), mouse: NSPoint(x: 500, y: 400), screens: [main])

        XCTAssertEqual(frame, NSRect(x: margin, y: 350, width: 1000 - 2 * margin, height: 100))
    }
}
