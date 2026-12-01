import XCTest
@testable import Pivot

final class BrowserCatalogTests: XCTestCase {
    func testExcludesItselfRemovesDuplicatesAndSortsByName() {
        let apps = [
            Browser.fixture("org.mozilla.firefox", "Firefox"),
            Browser.fixture("com.tgrange.pivot", "Pivot"),
            Browser.fixture("com.google.Chrome", "Google Chrome"),
            Browser.fixture("org.mozilla.firefox", "Firefox", path: "/Applications/Firefox Copy.app"),
            Browser.fixture("company.thebrowser.Browser", "arc"),
        ]

        let result = BrowserCatalog.selectable(apps, excluding: "com.tgrange.pivot")

        XCTAssertEqual(result.map(\.id), ["company.thebrowser.Browser", "org.mozilla.firefox", "com.google.Chrome"])
    }

    func testKeepsTheFirstOccurrenceOfADuplicate() {
        let apps = [
            Browser.fixture("org.mozilla.firefox", "Firefox"),
            Browser.fixture("org.mozilla.firefox", "Firefox", path: "/Applications/Firefox Copy.app"),
        ]

        let result = BrowserCatalog.selectable(apps, excluding: nil)

        XCTAssertEqual(result.map(\.appURL.path), ["/Applications/Firefox.app"])
    }

    func testHidesLinkRoutersThatDoNotOpenLocalFiles() {
        let hammerspoon = Browser.fixture("org.hammerspoon.Hammerspoon", "Hammerspoon", opensLocalFiles: false)

        let result = BrowserCatalog.selectable([Browser.fixture("com.apple.Safari", "Safari"), hammerspoon], excluding: nil)

        XCTAssertEqual(result.map(\.id), ["com.apple.Safari"])
    }

    func testKeepsLinkRoutersWhenNoRealBrowserIsFound() {
        let hammerspoon = Browser.fixture("org.hammerspoon.Hammerspoon", "Hammerspoon", opensLocalFiles: false)

        XCTAssertEqual(BrowserCatalog.selectable([hammerspoon], excluding: nil).map(\.id), ["org.hammerspoon.Hammerspoon"])
    }

    func testKeepsEverythingWhenOwnIdentifierIsUnknown() {
        let apps = [Browser.fixture("b", "B"), Browser.fixture("a", "A")]

        XCTAssertEqual(BrowserCatalog.selectable(apps, excluding: nil).map(\.id), ["a", "b"])
    }

    func testDetectsBrowsersThatOpenLocalFiles() {
        let safari: [[String: Any]] = [
            ["CFBundleURLName": "WebsiteURL", "CFBundleURLSchemes": ["http", "https"]],
            ["CFBundleURLName": "LocalfileURL", "CFBundleURLSchemes": ["file"]],
        ]

        XCTAssertTrue(BrowserCatalog.opensLocalFiles(urlTypes: safari))
    }

    func testDetectsLinkRoutersThatOnlyOpenWebLinks() {
        let hammerspoon: [[String: Any]] = [
            ["CFBundleURLSchemes": ["hammerspoon"]],
            ["CFBundleURLSchemes": ["http"]],
            ["CFBundleURLSchemes": ["https"]],
        ]

        XCTAssertFalse(BrowserCatalog.opensLocalFiles(urlTypes: hammerspoon))
        XCTAssertFalse(BrowserCatalog.opensLocalFiles(urlTypes: nil))
    }
}
