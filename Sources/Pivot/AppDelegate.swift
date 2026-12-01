import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let picker = PickerController()
    private var statusMenu: StatusMenu?
    private var launchedAsLoginItem = false
    private lazy var settings = SettingsWindow(onMenuBarIconChange: { [weak self] visible in
        self?.statusMenu?.setVisible(visible)
    })

    func applicationWillFinishLaunching(_ notification: Notification) {
        launchedAsLoginItem = Launch.isLoginItemEvent(NSAppleEventManager.shared().currentAppleEvent)
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        // Lu à la réception : ⌘ est encore enfoncée juste après un ⌘ + clic sur le lien.
        picker.handle(urls, askRequested: NSEvent.modifierFlags.contains(.command))
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusMenu = StatusMenu(
            onSetup: { [weak self] in self?.showSetup() },
            onSettings: { [weak self] in self?.settings.show() }
        )
        let isDefaultLaunch = notification.userInfo?[NSApplication.launchIsDefaultUserInfoKey] as? Bool
        let asLoginItem = launchedAsLoginItem || Launch.isLoginItemEvent(NSAppleEventManager.shared().currentAppleEvent)
        log.info("Default launch: \(String(describing: isDefaultLaunch), privacy: .public), login item: \(asLoginItem, privacy: .public)")
        perform(Launch.action(
            isDefaultLaunch: isDefaultLaunch,
            asLoginItem: asLoginItem,
            pivotIsSystemBrowser: SystemBrowser.isPivot,
            onboarded: Preferences.onboarded
        ))
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            perform(Launch.action(
                isDefaultLaunch: true,
                asLoginItem: false,
                pivotIsSystemBrowser: SystemBrowser.isPivot,
                onboarded: Preferences.onboarded
            ))
        }
        return true
    }

    private func perform(_ action: Launch.Action) {
        switch action {
        case .setup: showSetup()
        case .settings: settings.show()
        case .none: break
        }
    }

    private func showSetup() {
        activate()
        let browsers = BrowserCatalog.installed()
        let choice = SetupChoice(defaultID: Preferences.defaultBrowser(in: browsers)?.id ?? browsers.first?.id)
        let options = NSHostingView(rootView: SetupOptionsView(browsers: browsers, choice: choice))
        options.setFrameSize(options.fittingSize)

        let needsSystem = !SystemBrowser.isPivot
        let alert = NSAlert()
        alert.messageText = String(localized: "Which browser should open links?")
        alert.informativeText = String(localized: "Clicking a link opens it straight in this browser.\nTo pick another browser, ⌘-click the link: Pivot shows the list.\n\nYou can change this choice in Pivot’s settings.")
            + (needsSystem ? "\n\n" + String(localized: "macOS will then ask you to confirm Pivot as your Mac’s browser.") : "")
        alert.accessoryView = options
        alert.addButton(withTitle: needsSystem ? String(localized: "Continue") : String(localized: "OK"))
        alert.addButton(withTitle: String(localized: "Later"))
        guard alert.runModal() == .alertFirstButtonReturn else { return }

        Preferences.defaultBrowserID = choice.defaultID
        Preferences.onboarded = true
        if choice.opensAtLogin { LoginItem.set(enabled: true) }
        if needsSystem { SystemBrowser.makePivot() }
    }
}

private final class SetupChoice: ObservableObject {
    @Published var defaultID: String?
    @Published var opensAtLogin = true

    init(defaultID: String?) {
        self.defaultID = defaultID
    }
}

private struct SetupOptionsView: View {
    let browsers: [Browser]
    @ObservedObject var choice: SetupChoice

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            DefaultBrowserPicker(browsers: browsers, selection: $choice.defaultID)
                .labelsHidden()
                .frame(maxWidth: .infinity)
            Toggle("Open at login", isOn: $choice.opensAtLogin)
                .toggleStyle(.checkbox)
        }
        // NSAlert centre sa vue annexe : à la largeur du texte, elle s'aligne sur lui.
        .frame(width: 260, alignment: .leading)
    }
}

enum Launch {
    enum Action: Equatable {
        case setup, settings, none
    }

    /// Sans l'information, on suppose un lancement par lien : mieux vaut ne rien ouvrir
    /// que de fermer la fenêtre de choix et perdre le lien.
    static func action(isDefaultLaunch: Bool?, asLoginItem: Bool, pivotIsSystemBrowser: Bool, onboarded: Bool) -> Action {
        guard isDefaultLaunch == true, !asLoginItem else { return .none }
        return pivotIsSystemBrowser && onboarded ? .settings : .setup
    }

    /// Une ouverture de session arrive comme un lancement manuel, marqué seulement dans l'Apple Event.
    static func isLoginItemEvent(_ event: NSAppleEventDescriptor?) -> Bool {
        guard let event, event.eventID == AEEventID(kAEOpenApplication) else { return false }
        return event.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue == OSType(keyAELaunchedAsLogInItem)
    }
}
