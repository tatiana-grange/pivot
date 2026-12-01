import Foundation

extension Notification.Name {
    static let pivotSettingsChanged = Notification.Name("PivotSettingsChanged")
}

enum Preferences {
    static var defaults = UserDefaults.standard

    private static let defaultBrowserKey = "defaultBrowserID"
    private static let onboardedKey = "onboarded"
    private static let hidesMenuBarIconKey = "hidesMenuBarIcon"

    static var defaultBrowserID: String? {
        get { defaults.string(forKey: defaultBrowserKey) }
        set { defaults.set(newValue, forKey: defaultBrowserKey); changed() }
    }

    static var onboarded: Bool {
        get { defaults.bool(forKey: onboardedKey) }
        set { defaults.set(newValue, forKey: onboardedKey); changed() }
    }

    static var hidesMenuBarIcon: Bool {
        get { defaults.bool(forKey: hidesMenuBarIconKey) }
        set { defaults.set(newValue, forKey: hidesMenuBarIconKey); changed() }
    }

    static func defaultBrowser(in browsers: [Browser]) -> Browser? {
        browsers.first { $0.id == defaultBrowserID }
    }

    static func changed() {
        NotificationCenter.default.post(name: .pivotSettingsChanged, object: nil)
    }
}
