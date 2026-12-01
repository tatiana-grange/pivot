import AppKit
import SwiftUI

final class SettingsWindow {
    private var window: NSWindow?
    private let onMenuBarIconChange: (Bool) -> Void

    init(onMenuBarIconChange: @escaping (Bool) -> Void) {
        self.onMenuBarIconChange = onMenuBarIconChange
    }

    func show() {
        let window = window ?? makeWindow()
        self.window = window
        window.contentViewController = NSHostingController(
            rootView: SettingsView(model: SettingsModel(onMenuBarIconChange: onMenuBarIconChange))
        )
        if !window.isVisible { window.center() }
        activate()
        window.makeKeyAndOrderFront(nil)
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(contentRect: .zero, styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = String(localized: "Pivot Settings")
        window.isReleasedWhenClosed = false
        return window
    }
}

final class SettingsModel: ObservableObject {
    let browsers = BrowserCatalog.installed()
    private let onMenuBarIconChange: (Bool) -> Void
    private var observers: [NSObjectProtocol] = []
    private var isReloading = false

    @Published var defaultID: String? {
        didSet { if !isReloading { Preferences.defaultBrowserID = defaultID } }
    }
    @Published var opensAtLogin = false {
        didSet { if !isReloading { LoginItem.set(enabled: opensAtLogin) } }
    }
    @Published var waitsForLoginApproval = false
    @Published var showsMenuBarIcon = true {
        didSet { if !isReloading { onMenuBarIconChange(showsMenuBarIcon) } }
    }
    @Published var pivotIsSystemBrowser = false

    init(onMenuBarIconChange: @escaping (Bool) -> Void) {
        self.onMenuBarIconChange = onMenuBarIconChange
        reload()
        // Un réglage changé ailleurs (liste, barre des menus, Réglages Système) doit s'afficher ici.
        for name in [Notification.Name.pivotSettingsChanged, NSApplication.didBecomeActiveNotification] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.reload()
            })
        }
    }

    deinit {
        observers.forEach(NotificationCenter.default.removeObserver)
    }

    func makePivotSystemBrowser() {
        SystemBrowser.makePivot()
    }

    private func reload() {
        isReloading = true
        defer { isReloading = false }
        defaultID = Preferences.defaultBrowser(in: browsers)?.id
        let login = LoginItem.state
        opensAtLogin = login != .disabled
        waitsForLoginApproval = login == .requiresApproval
        showsMenuBarIcon = !Preferences.hidesMenuBarIcon
        pivotIsSystemBrowser = SystemBrowser.isPivot
    }
}

struct SettingsView: View {
    @ObservedObject var model: SettingsModel

    var body: some View {
        Form {
            Section {
                DefaultBrowserPicker(browsers: model.browsers, selection: $model.defaultID)
            } footer: {
                Text("⌘-click a link to always see the list")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section {
                Toggle("Open at login", isOn: $model.opensAtLogin)
                Toggle("Show icon in menu bar", isOn: $model.showsMenuBarIcon)
            } footer: {
                if model.waitsForLoginApproval {
                    Text("Waiting for your approval in System Settings.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if !model.pivotIsSystemBrowser {
                Section {
                    Button("Make Pivot Your Mac’s Browser…") { model.makePivotSystemBrowser() }
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 400)
        .fixedSize(horizontal: false, vertical: true)
    }
}
