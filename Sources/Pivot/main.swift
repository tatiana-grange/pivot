import AppKit
import ServiceManagement

// Appelé par `make uninstall` : sans ça, l'élément d'ouverture de session survit à l'app.
if CommandLine.arguments.contains("--unregister-login-item") {
    try? SMAppService.mainApp.unregister()
    exit(0)
}


let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
