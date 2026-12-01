import AppKit
import OSLog

let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Pivot", category: "app")

func activate() {
    if #available(macOS 14, *) {
        NSApp.activate()
    } else {
        NSApp.activate(ignoringOtherApps: true)
    }
}

func report(_ error: Error) {
    log.error("\(error.localizedDescription, privacy: .public)")
    activate()
    NSApp.presentError(error)
}
