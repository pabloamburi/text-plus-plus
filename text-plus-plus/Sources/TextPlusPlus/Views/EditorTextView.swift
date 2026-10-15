import AppKit

final class EditorTextView: NSTextView {
    var onStatsChanged: ((EditorStats) -> Void)?
    var onFileDropped: (([URL]) -> Void)?
    var currentFontSize: CGFloat = 13.0 {
        didSet {
            applyFont()
        }
    }

    private var tabWidthInSpaces = 4

    public var currentLanguage: SyntaxLanguage = .plainText {
        didSet {
            if oldValue != currentLanguage {
                applySyntaxHighlighting()
            }
        }
    }

    private var isHighlighting = false

    override init(frame frameRect: NSRect, textContainer: NSTextContainer?) {
        super.init(frame: frameRect, textContainer: textContainer)
        setupEditor()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupEditor()
    }

    private func setupEditor() {
        isRichText = false
        importsGraphics = false
        allowsUndo = true
        usesFindPanel = true
        isEditable = true
        isSelectable = true
        isGrammarCheckingEnabled = false
        isContinuousSpellCheckingEnabled = false

        isAutomaticQuoteSubstitutionEnabled = false
        isAutomaticDashSubstitutionEnabled = false
        isAutomaticTextReplacementEnabled = false
        isAutomaticDataDetectionEnabled = false
        isAutomaticLinkDetectionEnabled = false
        isAutomaticSpellingCorrectionEnabled = false

        textContainerInset = NSSize(width: 8, height: 8)
        drawsBackground = true
        backgroundColor = .textBackgroundColor
        textColor = .textColor
        insertionPointColor = .textColor

        applyFont()
    }

    func applyFont() {
        let baseFont = NSFont.monospacedSystemFont(ofSize: currentFontSize, weight: .regular)
        self.font = baseFont
        self.textColor = .textColor

        // Set Tab Stop width equal to 4 monospaced spaces
        let spaceWidth = (" " as NSString).size(withAttributes: [.font: baseFont]).width
        let tabInterval = max(16.0, spaceWidth * CGFloat(tabWidthInSpaces))

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.defaultTabInterval = tabInterval
        self.defaultParagraphStyle = paragraphStyle

        let attributes: [NSAttributedString.Key: Any] = [
            .font: baseFont,
            .foregroundColor: NSColor.textColor,
            .paragraphStyle: paragraphStyle
        ]
        self.typingAttributes = attributes

        applySyntaxHighlighting()
    }

    func applySyntaxHighlighting() {
        guard !isHighlighting else { return }
        isHighlighting = true
        defer { isHighlighting = false }

        guard let textStorage = self.textStorage else { return }

        SyntaxHighlighter.shared.highlight(
            textStorage: textStorage,
            language: currentLanguage,
            fontSize: currentFontSize,
            paragraphStyle: self.defaultParagraphStyle
        )
    }

    override func setSelectedRanges(_ ranges: [NSValue], affinity: NSSelectionAffinity, stillSelecting: Bool) {
        super.setSelectedRanges(ranges, affinity: affinity, stillSelecting: stillSelecting)
        recalculateStats()
        enclosingScrollView?.verticalRulerView?.needsDisplay = true
    }

    override func didChangeText() {
        super.didChangeText()
        if currentLanguage != .plainText {
            applySyntaxHighlighting()
        }
        recalculateStats()
        enclosingScrollView?.verticalRulerView?.needsDisplay = true
    }

    func recalculateStats() {
        guard let onStatsChanged = onStatsChanged else { return }

        let nsString = string as NSString
        let length = nsString.length
        let selRange = selectedRange()

        var line = 1
        var col = 1

        let safeLocation = min(selRange.location, length)
        var index = 0
        while index < safeLocation {
            let char = nsString.character(at: index)
            if char == 0x0A { // \n
                line += 1
                col = 1
            } else if char == 0x0D { // \r
                if index + 1 < safeLocation && nsString.character(at: index + 1) == 0x0A {
                    index += 1
                }
                line += 1
                col = 1
            } else {
                col += 1
            }
            index += 1
        }

        // Fast total line count & word count
        var totalLines = 1
        var wordCount = 0
        var inWord = false

        for i in 0..<length {
            let ch = nsString.character(at: i)
            if ch == 0x0A {
                totalLines += 1
            }
            if let scalar = UnicodeScalar(ch), CharacterSet.whitespacesAndNewlines.contains(scalar) {
                inWord = false
            } else if !inWord {
                inWord = true
                wordCount += 1
            }
        }

        let stats = EditorStats(
            line: line,
            column: col,
            totalLines: max(1, totalLines),
            wordCount: wordCount,
            characterCount: length,
            selectedCharacters: selRange.length
        )

        onStatsChanged(stats)
    }

    override func insertTab(_ sender: Any?) {
        let spaces = String(repeating: " ", count: tabWidthInSpaces)
        insertText(spaces, replacementRange: selectedRange())
    }

    // MARK: - Drag & Drop Handling
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        let pboard = sender.draggingPasteboard
        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL], !urls.isEmpty {
            return .copy
        }
        return super.draggingEntered(sender)
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        let pboard = sender.draggingPasteboard
        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL], !urls.isEmpty {
            return .copy
        }
        return super.draggingUpdated(sender)
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let pboard = sender.draggingPasteboard
        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL], !urls.isEmpty {
            onFileDropped?(urls)
            return true
        }
        return super.performDragOperation(sender)
    }
}
