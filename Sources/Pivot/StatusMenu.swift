import AppKit

final class StatusMenu: NSObject, NSMenuDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let onSetup: () -> Void
    private let onSettings: () -> Void

    init(onSetup: @escaping () -> Void, onSettings: @escaping () -> Void) {
        self.onSetup = onSetup
        self.onSettings = onSettings
        super.init()
        statusItem.button?.image = Self.icon
        statusItem.button?.toolTip = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
        statusItem.isVisible = !Preferences.hidesMenuBarIcon
    }

    func setVisible(_ visible: Bool) {
        Preferences.hidesMenuBarIcon = !visible
        statusItem.isVisible = visible
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        if !SystemBrowser.isPivot {
            addItem(to: menu, String(localized: "Make Pivot Your Mac’s Browser…"), #selector(setup))
        }
        let login = addItem(to: menu, String(localized: "Open at Login"), #selector(toggleLogin))
        switch LoginItem.state {
        case .enabled: login.state = .on
        case .requiresApproval: login.state = .mixed
        case .disabled: login.state = .off
        }

        addItem(to: menu, String(localized: "Hide Menu Bar Icon…"), #selector(hide))
        addItem(to: menu, String(localized: "Settings…"), #selector(openSettings), key: ",")

        menu.addItem(.separator())
        addItem(to: menu, String(localized: "Quit Pivot"), #selector(quit), key: "q")
    }

    @discardableResult
    private func addItem(to menu: NSMenu, _ title: String, _ action: Selector, key: String = "") -> NSMenuItem {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: key)
        item.target = self
        return item
    }

    @objc private func setup() {
        onSetup()
    }

    @objc private func toggleLogin() {
        LoginItem.set(enabled: LoginItem.state == .disabled)
    }

    @objc private func hide() {
        activate()
        let alert = NSAlert()
        alert.messageText = String(localized: "Hide Pivot’s icon?")
        alert.informativeText = String(localized: "Links still go through Pivot. To change its settings, open Pivot again from Spotlight or the Applications folder.")
        alert.addButton(withTitle: String(localized: "Hide"))
        alert.addButton(withTitle: String(localized: "Cancel"))
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        setVisible(false)
    }

    @objc private func openSettings() {
        onSettings()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    /// Le carré à bande de l'icône de l'app, en image modèle pour suivre le thème de la barre.
    private static let icon: NSImage = {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { rect in
            let square = rect.insetBy(dx: 2, dy: 2)
            let shape = NSBezierPath(roundedRect: square, xRadius: 3.5, yRadius: 3.5)
            let stripeWidth: CGFloat = 2.5
            shape.append(NSBezierPath(rect: NSRect(x: rect.midX - stripeWidth / 2, y: square.minY, width: stripeWidth, height: square.height)))
            shape.windingRule = .evenOdd
            NSColor.black.setFill()
            shape.fill()
            return true
        }
        image.isTemplate = true
        return image
    }()
}
