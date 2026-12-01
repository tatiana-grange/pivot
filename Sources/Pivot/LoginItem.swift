import AppKit
import ServiceManagement

enum LoginItem {
    enum State {
        case enabled, disabled, requiresApproval
    }

    static var state: State {
        switch SMAppService.mainApp.status {
        case .enabled: return .enabled
        case .requiresApproval: return .requiresApproval
        default: return .disabled
        }
    }

    static func set(enabled: Bool) {
        switch (enabled, state) {
        case (true, .enabled), (false, .disabled):
            return
        case (true, .requiresApproval):
            askForApproval()
        case (true, .disabled):
            perform(SMAppService.mainApp.register)
            if state == .requiresApproval { askForApproval() }
        case (false, _):
            perform(SMAppService.mainApp.unregister)
        }
        Preferences.changed()
    }

    private static func perform(_ action: () throws -> Void) {
        do {
            try action()
        } catch {
            report(error)
        }
    }

    private static func askForApproval() {
        activate()
        let alert = NSAlert()
        alert.messageText = String(localized: "Allow Pivot to open at login")
        alert.informativeText = String(localized: "macOS needs your approval: turn on Pivot in System Settings › General › Login Items.")
        alert.addButton(withTitle: String(localized: "Open System Settings"))
        alert.addButton(withTitle: String(localized: "Later"))
        if alert.runModal() == .alertFirstButtonReturn { SMAppService.openSystemSettingsLoginItems() }
    }
}
