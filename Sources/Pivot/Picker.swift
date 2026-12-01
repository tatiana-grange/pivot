import AppKit
import Carbon.HIToolbox
import SwiftUI

final class PickerController: NSObject, NSWindowDelegate {
    private var pending: [URL] = []
    private var panel: NSPanel?
    private var keyMonitor: Any?

    func handle(_ urls: [URL], askRequested: Bool) {
        let browsers = BrowserCatalog.installed()
        switch Routing.route(askRequested: askRequested, defaultBrowser: Preferences.defaultBrowser(in: browsers)) {
        case .open(let browser):
            urls.forEach { BrowserCatalog.open($0, with: browser) }
        case .ask:
            pending.append(contentsOf: urls)
            if panel == nil { showNext() }
        }
    }

    private func showNext() {
        guard !pending.isEmpty else { return }
        show(url: pending.removeFirst())
    }

    private func show(url: URL) {
        let browsers = BrowserCatalog.installed()
        let pick: (Browser) -> Void = { [weak self] browser in
            BrowserCatalog.open(url, with: browser)
            self?.finish(picked: true)
        }
        let hosting = NSHostingView(rootView: PickerView(
            url: url,
            browsers: browsers,
            defaultID: Preferences.defaultBrowserID,
            onPick: pick,
            onSetDefault: { Preferences.defaultBrowserID = $0 }
        ))
        if #available(macOS 13.3, *) { hosting.safeAreaRegions = [] }

        // Panneau non activant : il reçoit le clavier même si macOS 14+ refuse d'activer l'app.
        let panel = NSPanel(
            contentRect: .zero,
            styleMask: [.titled, .closable, .fullSizeContentView, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        for button in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
            panel.standardWindowButton(button)?.isHidden = true
        }
        panel.isMovableByWindowBackground = true
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.level = .floating
        panel.worksWhenModal = true
        panel.contentView = hosting
        let size = panel.frameRect(forContentRect: NSRect(origin: .zero, size: hosting.fittingSize)).size
        let screens = NSScreen.screens.map { ScreenArea(frame: $0.frame, visibleFrame: $0.visibleFrame) }
        panel.setFrame(Placement.frame(size: size, mouse: NSEvent.mouseLocation, screens: screens), display: false)
        panel.delegate = self
        self.panel = panel

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            if Int(event.keyCode) == kVK_Escape {
                self.finish(picked: false)
                return nil
            }
            if let index = Shortcut.browserIndex(for: event.charactersIgnoringModifiers, count: browsers.count) {
                pick(browsers[index])
                return nil
            }
            return event
        }

        activate()
        panel.makeKeyAndOrderFront(nil)
    }

    func windowDidResignKey(_ notification: Notification) {
        finish(picked: false)
    }

    private func finish(picked: Bool) {
        close()
        if !pending.isEmpty {
            showNext()
        } else if !picked {
            NSApp.hide(nil)
        }
    }

    private func close() {
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = nil
        panel?.delegate = nil
        panel?.close()
        panel = nil
    }
}

enum Routing {
    enum Decision: Equatable {
        case open(Browser)
        case ask
    }

    static func route(askRequested: Bool, defaultBrowser: Browser?) -> Decision {
        guard !askRequested, let defaultBrowser else { return .ask }
        return .open(defaultBrowser)
    }
}

enum Shortcut {
    static func browserIndex(for characters: String?, count: Int) -> Int? {
        guard let characters, let n = Int(characters), (1...9).contains(n), n <= count else { return nil }
        return n - 1
    }
}

struct ScreenArea {
    let frame: NSRect
    let visibleFrame: NSRect
}

enum Placement {
    static let margin: CGFloat = 8

    /// Centre la fenêtre sur le curseur, réduite et décalée pour rester dans l'écran du curseur.
    static func frame(size: NSSize, mouse: NSPoint, screens: [ScreenArea]) -> NSRect {
        let centered = NSPoint(x: mouse.x - size.width / 2, y: mouse.y - size.height / 2)
        guard let screen = screens.first(where: { NSMouseInRect(mouse, $0.frame, false) }) ?? screens.first else {
            return NSRect(origin: centered, size: size)
        }
        let area = screen.visibleFrame.insetBy(dx: margin, dy: margin)
        let fitted = NSSize(width: min(size.width, area.width), height: min(size.height, area.height))
        let x = min(max(mouse.x - fitted.width / 2, area.minX), area.maxX - fitted.width)
        let y = min(max(mouse.y - fitted.height / 2, area.minY), area.maxY - fitted.height)
        return NSRect(x: x, y: y, width: fitted.width, height: fitted.height)
    }
}

struct PickerView: View {
    let url: URL
    let browsers: [Browser]
    @State private var defaultID: String?
    let onPick: (Browser) -> Void
    let onSetDefault: (String?) -> Void

    init(url: URL, browsers: [Browser], defaultID: String?, onPick: @escaping (Browser) -> Void, onSetDefault: @escaping (String?) -> Void) {
        self.url = url
        self.browsers = browsers
        _defaultID = State(initialValue: defaultID)
        self.onPick = onPick
        self.onSetDefault = onSetDefault
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(url.host(percentEncoded: false) ?? url.absoluteString)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.middle)
                .padding(.horizontal, 8)
                .help(url.absoluteString)

            if browsers.isEmpty {
                Text("No browser found.")
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(browsers.enumerated()), id: \.element.id) { index, browser in
                        BrowserRow(
                            browser: browser,
                            shortcut: index < 9 ? index + 1 : nil,
                            isDefault: browser.id == defaultID
                        ) {
                            onPick(browser)
                        }
                        .contextMenu {
                            Toggle("Default browser", isOn: Binding(
                                get: { browser.id == defaultID },
                                set: { isOn in
                                    defaultID = isOn ? browser.id : nil
                                    onSetDefault(defaultID)
                                }
                            ))
                        }
                    }
                }
            }
        }
        .padding(6)
        .frame(width: 220)
        .ignoresSafeArea()
    }
}

private struct BrowserRow: View {
    let browser: Browser
    let shortcut: Int?
    let isDefault: Bool
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(nsImage: browser.smallIcon)
                Text(browser.name)
                    .lineLimit(1)
                if isDefault {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .help("Default browser")
                }
                Spacer(minLength: 8)
                if let shortcut {
                    Text(String(shortcut))
                        .font(.callout.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 5)
                    .fill(hovering ? Color.accentColor.opacity(0.25) : .clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .help(browser.appURL.path(percentEncoded: false))
    }
}
