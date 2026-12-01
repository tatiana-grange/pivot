import AppKit
import UniformTypeIdentifiers

enum SystemBrowser {
    static var isPivot: Bool {
        guard let current = NSWorkspace.shared.urlForApplication(toOpen: BrowserCatalog.probeURL) else {
            return false
        }
        return Bundle(url: current)?.bundleIdentifier == Bundle.main.bundleIdentifier
    }

    static func makePivot() {
        let me = Bundle.main.bundleURL
        Task { @MainActor in
            let workspace = NSWorkspace.shared
            do {
                try await workspace.setDefaultApplication(at: me, toOpenURLsWithScheme: "http")
                try await workspace.setDefaultApplication(at: me, toOpenURLsWithScheme: "https")
                try await workspace.setDefaultApplication(at: me, toOpen: .html)
                Preferences.changed()
            } catch {
                report(error)
            }
        }
    }
}
