import AppKit

public final class SyntaxHighlighter {
    public static let shared = SyntaxHighlighter()

    private init() {}

    public func highlight(
        textStorage: NSTextStorage,
        language: SyntaxLanguage,
        fontSize: CGFloat,
        paragraphStyle: NSParagraphStyle?
    ) {
        let length = textStorage.length
        if length == 0 { return }

        let fullRange = NSRange(location: 0, length: length)
        let baseFont = StorageManager.shared.editorFontStyle.font(ofSize: fontSize)
        let textColor = StorageManager.shared.effectiveEditorText

        var defaultAttrs: [NSAttributedString.Key: Any] = [
            .font: baseFont,
            .foregroundColor: textColor
        ]
        if let style = paragraphStyle {
            defaultAttrs[.paragraphStyle] = style
        }

        switch language {
        case .plainText, .json:
            textStorage.beginEditing()
            textStorage.setAttributes(defaultAttrs, range: fullRange)
            textStorage.endEditing()

        case .xml:
            let tokens = XMLParserLexer.tokenize(text: textStorage.string)
            let theme = SyntaxTheme.shared

            textStorage.beginEditing()
            // Reset to default font and color
            textStorage.setAttributes(defaultAttrs, range: fullRange)

            // Apply token colors
            for token in tokens {
                let color = theme.color(for: token.type)
                textStorage.addAttribute(.foregroundColor, value: color, range: token.range)
            }
            textStorage.endEditing()
        }
    }
}

