import AppKit
import XCTest
@testable import Pivot

final class LaunchTests: XCTestCase {
    func testFirstManualLaunchShowsSetup() {
        XCTAssertEqual(Launch.action(isDefaultLaunch: true, asLoginItem: false, pivotIsSystemBrowser: false, onboarded: false), .setup)
        XCTAssertEqual(Launch.action(isDefaultLaunch: true, asLoginItem: false, pivotIsSystemBrowser: true, onboarded: false), .setup)
    }

    func testManualLaunchShowsSetupWhenPivotIsNoLongerTheSystemBrowser() {
        XCTAssertEqual(Launch.action(isDefaultLaunch: true, asLoginItem: false, pivotIsSystemBrowser: false, onboarded: true), .setup)
    }

    func testManualLaunchOnceConfiguredOpensSettings() {
        XCTAssertEqual(Launch.action(isDefaultLaunch: true, asLoginItem: false, pivotIsSystemBrowser: true, onboarded: true), .settings)
    }

    func testLaunchByLinkOpensNothing() {
        XCTAssertEqual(Launch.action(isDefaultLaunch: false, asLoginItem: false, pivotIsSystemBrowser: false, onboarded: false), .none)
        XCTAssertEqual(Launch.action(isDefaultLaunch: nil, asLoginItem: false, pivotIsSystemBrowser: false, onboarded: false), .none)
    }

    func testLaunchAtLoginOpensNothing() {
        XCTAssertEqual(Launch.action(isDefaultLaunch: true, asLoginItem: true, pivotIsSystemBrowser: true, onboarded: true), .none)
        XCTAssertEqual(Launch.action(isDefaultLaunch: true, asLoginItem: true, pivotIsSystemBrowser: false, onboarded: false), .none)
    }

    func testRecognizesTheLoginItemLaunchEvent() {
        XCTAssertTrue(Launch.isLoginItemEvent(openApplicationEvent(launchedAsLoginItem: true)))
    }

    func testIgnoresAnOrdinaryLaunchEvent() {
        XCTAssertFalse(Launch.isLoginItemEvent(openApplicationEvent(launchedAsLoginItem: false)))
        XCTAssertFalse(Launch.isLoginItemEvent(nil))
    }

    private func openApplicationEvent(launchedAsLoginItem: Bool) -> NSAppleEventDescriptor {
        let event = NSAppleEventDescriptor(
            eventClass: AEEventClass(kCoreEventClass),
            eventID: AEEventID(kAEOpenApplication),
            targetDescriptor: nil,
            returnID: AEReturnID(kAutoGenerateReturnID),
            transactionID: AETransactionID(kAnyTransactionID)
        )
        if launchedAsLoginItem {
            event.setParam(NSAppleEventDescriptor(enumCode: OSType(keyAELaunchedAsLogInItem)), forKeyword: AEKeyword(keyAEPropData))
        }
        return event
    }
}
