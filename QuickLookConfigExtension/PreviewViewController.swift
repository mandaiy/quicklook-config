import Cocoa
import Quartz
import QuickLookConfigKit

/// View controller that renders the Quick Look preview of a configuration file.
///
/// It provides scrollable text display using `NSScrollView` + `NSTextView`.
/// The text is non-editable but selectable, and syntax-highlighted with Highlightr.
final class PreviewViewController: NSViewController, QLPreviewingController {

    private let scrollView = NSScrollView()
    private let textView = NSTextView()

    override func loadView() {
        view = NSView(frame: NSRect(x: 0, y: 0, width: 800, height: 600))
        configureUI()
    }

    private func configureUI() {
        // Non-editable but selectable (copyable), with find-panel support.
        textView.isEditable = false
        textView.isSelectable = true
        textView.usesFindPanel = true
        textView.drawsBackground = true

        // 16pt inner padding, 13pt monospaced font.
        textView.textContainerInset = NSSize(width: 16, height: 16)
        textView.font = .monospacedSystemFont(ofSize: 13, weight: .regular)

        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true

        // Show only the vertical scroller automatically.
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.documentView = textView
        scrollView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    // MARK: - QLPreviewingController

    /// Preview request for a file.
    func preparePreviewOfFile(at url: URL) async throws {
        let data = try Data(contentsOf: url)
        // Treat the file as corrupt if it cannot be decoded as UTF-8.
        guard let text = String(data: data, encoding: .utf8) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        render(text: text, language: language(for: url))
    }

    /// Preview request from search results such as Spotlight.
    func preparePreviewOfSearchableItem(identifier: String, queryString: String?) async throws {
        guard let url = URL(string: identifier), url.isFileURL else {
            throw CocoaError(.fileReadUnsupportedScheme)
        }
        try await preparePreviewOfFile(at: url)
    }

    // MARK: - Rendering

    /// Determine the target language from the URL. The file extension takes priority,
    /// falling back to the UTType when the extension is inconclusive.
    /// If neither can determine the language, it is treated as YAML.
    private func language(for url: URL) -> SyntaxLanguage {
        if let byExtension = SyntaxLanguage(pathExtension: url.pathExtension) {
            return byExtension
        }
        if let contentType = try? url.resourceValues(forKeys: [.contentTypeKey]).contentType,
           let byContentType = SyntaxLanguage(contentType: contentType) {
            return byContentType
        }
        return .yaml
    }

    private func render(text: String, language: SyntaxLanguage) {
        let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        let isDarkMode = view.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua

        let result = SyntaxHighlighter.highlight(text, language: language, isDarkMode: isDarkMode, font: font)

        if let backgroundColor = result.backgroundColor {
            textView.backgroundColor = backgroundColor
        }
        textView.textStorage?.setAttributedString(result.text)
    }
}
