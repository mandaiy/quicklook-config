import Cocoa

/// Minimal host app whose only purpose is to deliver the Quick Look extension to macOS.
///
/// Building and running it once makes macOS register the Quick Look extension automatically.
/// It has no responsibility beyond registering the extension.
@main
final class AppDelegate: NSObject, NSApplicationDelegate {

    private var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 460, height: 200),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "QuickLook Config"
        window.center()
        window.contentView = makeContentView()

        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        self.window = window
    }

    /// Terminate the app when the last window is closed.
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    private func makeContentView() -> NSView {
        let label = NSTextField(wrappingLabelWithString: """
        The QuickLook Config extension has been installed.

        Select a YAML / JSON / TOML file in Finder and \
        press the space bar to preview its contents.

        You can close this window.
        """)
        label.alignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false

        let container = NSView()
        container.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
            label.centerYAnchor.constraint(equalTo: container.centerYAnchor),
        ])
        return container
    }
}
