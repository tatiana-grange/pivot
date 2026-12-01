import AppKit

struct Browser: Identifiable, Equatable {
    let id: String
    let name: String
    let appURL: URL
    var opensLocalFiles = true

    var icon: NSImage { NSWorkspace.shared.icon(forFile: appURL.path(percentEncoded: false)) }

    var smallIcon: NSImage {
        let image = icon.copy() as! NSImage
        image.size = NSSize(width: 16, height: 16)
        return image
    }
}

enum BrowserCatalog {
    static let probeURL = URL(string: "https://example.com")!

    static func installed() -> [Browser] {
        let apps = NSWorkspace.shared.urlsForApplications(toOpen: probeURL).map { appURL in
            let bundle = Bundle(url: appURL)
            return Browser(
                id: bundle?.bundleIdentifier ?? appURL.path(percentEncoded: false),
                name: appURL.deletingPathExtension().lastPathComponent,
                appURL: appURL,
                opensLocalFiles: opensLocalFiles(urlTypes: bundle?.object(forInfoDictionaryKey: "CFBundleURLTypes"))
            )
        }
        return selectable(apps, excluding: Bundle.main.bundleIdentifier)
    }

    /// Les vrais navigateurs déclarent aussi `file://` ; les routeurs de liens (Hammerspoon…) seulement http(s).
    static func opensLocalFiles(urlTypes: Any?) -> Bool {
        let types = urlTypes as? [[String: Any]] ?? []
        return types.contains { ($0["CFBundleURLSchemes"] as? [String])?.contains("file") == true }
    }

    static func selectable(_ apps: [Browser], excluding ownID: String?) -> [Browser] {
        let browsers = apps.filter(\.opensLocalFiles)
        var seen = Set<String>()
        return (browsers.isEmpty ? apps : browsers)
            .filter { $0.id != ownID && seen.insert($0.id).inserted }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    static func open(_ url: URL, with browser: Browser) {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        NSWorkspace.shared.open([url], withApplicationAt: browser.appURL, configuration: configuration) { _, error in
            guard let error else { return }
            DispatchQueue.main.async { report(error) }
        }
    }
}
