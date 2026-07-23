import AppKit
import Highlightr
import UniformTypeIdentifiers

/// A language that can be previewed.
public enum SyntaxLanguage: CaseIterable {
    case yaml
    case json
    case toml

    /// The language name passed to Highlightr (highlight.js).
    ///
    /// highlight.js has no dedicated language for TOML; its `ini` definition covers TOML as well.
    var highlightrName: String {
        switch self {
        case .yaml: return "yaml"
        case .json: return "json"
        case .toml: return "ini"
        }
    }

    /// Determine the language from a file extension (case-insensitive).
    public init?(pathExtension: String) {
        switch pathExtension.lowercased() {
        case "yml", "yaml": self = .yaml
        case "json": self = .json
        case "toml": self = .toml
        default: return nil
        }
    }

    /// Determine the language from a `UTType`. Used as a fallback when the extension is inconclusive.
    public init?(contentType: UTType) {
        if contentType.conforms(to: .yaml) {
            self = .yaml
        } else if contentType.conforms(to: .json) {
            self = .json
        } else if contentType.identifier == "public.toml" || contentType.identifier == "org.tomllang.toml" {
            self = .toml
        } else {
            return nil
        }
    }
}

/// Helper that converts text into a syntax-highlighted `NSAttributedString`.
///
/// The rendering logic is consolidated here so it can be used from both the Quick Look
/// extension and the Swift package.
/// If Highlightr fails to initialize or highlight, it falls back to plain monospaced text.
public enum SyntaxHighlighter {

    /// The highlight result. `text` is the attributed string to render, and `backgroundColor`
    /// is the theme background color (or `nil` if it cannot be obtained).
    public struct Result {
        public let text: NSAttributedString
        public let backgroundColor: NSColor?
    }

    /// Highlight the given text.
    ///
    /// - Parameters:
    ///   - text: The text to highlight.
    ///   - language: The language to use for highlighting.
    ///   - isDarkMode: `true` for dark mode. Switches the theme between light and dark.
    ///   - font: The monospaced font to render with.
    public static func highlight(
        _ text: String,
        language: SyntaxLanguage,
        isDarkMode: Bool,
        font: NSFont
    ) -> Result {
        guard let highlightr = Highlightr() else {
            return Result(text: plainText(text, font: font), backgroundColor: nil)
        }

        highlightr.setTheme(to: isDarkMode ? "atom-one-dark" : "atom-one-light")
        highlightr.theme.setCodeFont(font)

        guard let highlighted = highlightr.highlight(text, as: language.highlightrName) else {
            return Result(text: plainText(text, font: font), backgroundColor: highlightr.theme.themeBackgroundColor)
        }

        return Result(text: highlighted, backgroundColor: highlightr.theme.themeBackgroundColor)
    }

    private static func plainText(_ text: String, font: NSFont) -> NSAttributedString {
        NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: NSColor.textColor,
            ]
        )
    }
}
