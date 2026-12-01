import AppKit
import SwiftUI
import XCTest
@testable import Pivot

/// Rend la liste des navigateurs en PNG pour les captures de l'App Store.
/// Ne tourne que si PIVOT_SCREENSHOTS donne le dossier de sortie.
final class ScreenshotTests: XCTestCase {
    @MainActor
    func testRenderPicker() throws {
        guard let output = ProcessInfo.processInfo.environment["PIVOT_SCREENSHOTS"] else {
            throw XCTSkip("PIVOT_SCREENSHOTS non défini")
        }
        let browsers = BrowserCatalog.installed()
        let url = URL(string: "https://www.wikipedia.org/wiki/Mac")!

        for appearance in [NSAppearance.Name.aqua, .darkAqua] {
            for defaultID in [nil, browsers.first?.id] {
                let view = PickerView(url: url, browsers: browsers, defaultID: defaultID, onPick: { _ in }, onSetDefault: { _ in })
                let suffix = (appearance == .aqua ? "light" : "dark") + (defaultID == nil ? "" : "-default")
                try render(view, appearance: appearance, to: URL(fileURLWithPath: output).appendingPathComponent("picker-\(suffix).png"))
            }
        }
    }

    @MainActor
    private func render(_ view: some View, appearance: NSAppearance.Name, to file: URL) throws {
        let dark = appearance == .darkAqua
        let scale: CGFloat = 4
        let base = NSHostingView(rootView: view)
        let size = base.fittingSize
        // Vue agrandie avant le rendu : cacheDisplay dessine à 1x, le texte reste ainsi net.
        let hosting = NSHostingView(rootView: view
            .background(dark ? Color(white: 0.17) : Color(white: 0.96))
            .scaleEffect(scale, anchor: .topLeading)
            .frame(width: size.width * scale, height: size.height * scale, alignment: .topLeading))
        hosting.appearance = NSAppearance(named: appearance)
        hosting.frame = NSRect(x: 0, y: 0, width: size.width * scale, height: size.height * scale)
        let window = NSWindow(contentRect: hosting.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.contentView = hosting
        hosting.layoutSubtreeIfNeeded()
        let rep = try XCTUnwrap(hosting.bitmapImageRepForCachingDisplay(in: hosting.bounds))
        hosting.cacheDisplay(in: hosting.bounds, to: rep)
        try XCTUnwrap(rep.representation(using: .png, properties: [:])).write(to: file)
    }
}
