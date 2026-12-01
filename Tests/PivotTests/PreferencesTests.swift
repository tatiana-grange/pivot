import XCTest
@testable import Pivot

final class PreferencesTests: XCTestCase {
    private let suite = "PivotPreferencesTests"
    private let safari = Browser.fixture("com.apple.Safari", "Safari")
    private let firefox = Browser.fixture("org.mozilla.firefox", "Firefox")

    override func setUp() {
        UserDefaults().removePersistentDomain(forName: suite)
        Preferences.defaults = UserDefaults(suiteName: suite)!
    }

    override func tearDown() {
        UserDefaults().removePersistentDomain(forName: suite)
        Preferences.defaults = .standard
    }

    private func reopen() {
        Preferences.defaults = UserDefaults(suiteName: suite)!
    }

    func testHiddenMenuBarIconStaysHidden() {
        Preferences.hidesMenuBarIcon = true
        reopen()

        XCTAssertTrue(Preferences.hidesMenuBarIcon)
    }

    func testAlwaysAskClearsTheDefaultBrowser() {
        Preferences.defaultBrowserID = safari.id
        Preferences.defaultBrowserID = nil
        reopen()

        XCTAssertNil(Preferences.defaultBrowserID)
    }

    func testFindsTheDefaultBrowserAmongInstalledOnes() {
        Preferences.defaultBrowserID = safari.id

        XCTAssertEqual(Preferences.defaultBrowser(in: [firefox, safari]), safari)
    }

    func testIgnoresADefaultBrowserThatIsNoLongerInstalled() {
        Preferences.defaultBrowserID = "com.google.Chrome"

        XCTAssertNil(Preferences.defaultBrowser(in: [firefox, safari]))
    }

    func testIgnoresADefaultBrowserHiddenByTheFilter() {
        let hammerspoon = Browser.fixture("org.hammerspoon.Hammerspoon", "Hammerspoon", opensLocalFiles: false)
        Preferences.defaultBrowserID = hammerspoon.id

        let browsers = BrowserCatalog.selectable([safari, hammerspoon], excluding: nil)

        XCTAssertEqual(Routing.route(askRequested: false, defaultBrowser: Preferences.defaultBrowser(in: browsers)), .ask)
    }
}
