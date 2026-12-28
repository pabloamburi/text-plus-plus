import AppKit

final class LineNumberRulerView: NSRulerView {
    private var lineStartIndices: [Int] = [0]
    private var cachedStringLength: Int = 0

    private let font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular)
    private let activeFont = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .semibold)

    private var digitWidth: CGFloat = 7.0

    init(textView: NSTextView) {
        super.init(scrollView: textView.enclosingScrollView, orientation: .verticalRuler)
        self.clientView = textView
        self.ruleThickness = 40.0

        let attrs: [NSAttributedString.Key: Any] = [.font: font]
        self.digitWidth = ("8" as NSString).size(withAttributes: attrs).width

        updateLineIndices(for: textView.string)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(textDidChange(_:)),
            name: NSText.didChangeNotification,
            object: textView
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(frameOrBoundsDidChange(_:)),
            name: NSView.frameDidChangeNotification,
            object: textView
        )
        if let clipView = textView.enclosingScrollView?.contentView {
            clipView.postsBoundsChangedNotifications = true
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(frameOrBoundsDidChange(_:)),
                name: NSView.boundsDidChangeNotification,
                object: clipView
            )
        }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(themeDidChange(_:)),
            name: .appThemeDidChange,
            object: nil
        )
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func themeDidChange(_ notification: Notification) {
        needsDisplay = true
    }

    @objc private func frameOrBoundsDidChange(_ notification: Notification) {
        needsDisplay = true
    }

    @objc private func textDidChange(_ notification: Notification) {
        guard let textView = clientView as? NSTextView else { return }
        updateLineIndices(for: textView.string)
        updateThickness()
        needsDisplay = true
    }

    func invalidateLineNumbers() {
        guard let textView = clientView as? NSTextView else { return }
        updateLineIndices(for: textView.string)
        updateThickness()
        needsDisplay = true
    }

    public var totalLinesCount: Int {
        return lineStartIndices.count
    }

    private func updateLineIndices(for text: String) {
        var indices = [0]
        let nsText = text as NSString
        let length = nsText.length
        cachedStringLength = length

        var index = 0
        while index < length {
            var lineStart = 0
            var lineEnd = 0
            var contentsEnd = 0
            nsText.getLineStart(&lineStart, end: &lineEnd, contentsEnd: &contentsEnd, for: NSRange(location: index, length: 0))
            if lineEnd > index {
                index = lineEnd
                if index < length {
                    indices.append(index)
                }
            } else {
                break
            }
        }

        if length > 0 && (nsText.character(at: length - 1) == 0x0A || nsText.character(at: length - 1) == 0x0D) {
            indices.append(length)
        }

        lineStartIndices = indices
    }

    private func updateThickness() {
        let digits = max(2, String(lineStartIndices.count).count)
        let requiredThickness = max(38.0, CGFloat(digits) * digitWidth + 20.0)
        if abs(ruleThickness - requiredThickness) > 1.0 {
            ruleThickness = requiredThickness
        }
    }

    func lineNumber(for characterIndex: Int) -> Int {
        if lineStartIndices.isEmpty { return 1 }
        var low = 0
        var high = lineStartIndices.count - 1

        while low <= high {
            let mid = (low + high) / 2
            let start = lineStartIndices[mid]
            if start == characterIndex {
                return mid + 1
            } else if start < characterIndex {
                low = mid + 1
            } else {
                high = mid - 1
            }
        }
        return high + 1
    }

    override var isOpaque: Bool {
        return true
    }

    override func draw(_ dirtyRect: NSRect) {
        drawHashMarksAndLabels(in: bounds)
    }

    override func drawHashMarksAndLabels(in rect: NSRect) {
        guard let textView = clientView as? NSTextView,
              let layoutManager = textView.layoutManager,
              let textContainer = textView.textContainer else {
            return
        }

        let drawRect = bounds
        if drawRect.isEmpty { return }

        NSGraphicsContext.current?.saveGraphicsState()
        defer { NSGraphicsContext.current?.restoreGraphicsState() }
        let clipPath = NSBezierPath(rect: drawRect)
        clipPath.addClip()

        let theme = StorageManager.shared.appTheme

        // Fill entire ruler bounds to prevent partial-blit white bands during scrolling
        theme.rulerBackground.setFill()
        drawRect.fill()

        // Subtle right border separating ruler from text view
        let borderRect = NSRect(x: bounds.width - 1, y: 0, width: 1, height: bounds.height)
        theme.separatorLine.setFill()
        borderRect.fill()

        let content = textView.string as NSString
        if content.length != cachedStringLength {
            updateLineIndices(for: textView.string)
            updateThickness()
        }

        let visibleRect = textView.visibleRect
        // Use normalized x: 0 for glyph range search in container
        let searchRect = NSRect(x: 0, y: visibleRect.origin.y, width: max(100, textContainer.containerSize.width), height: visibleRect.height)
        let visibleGlyphRange = layoutManager.glyphRange(forBoundingRect: searchRect, in: textContainer)

        let selectedRange = textView.selectedRange()
        let currentLine = lineNumber(for: selectedRange.location)

        let normalAttributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: theme.rulerText
        ]

        let activeAttributes: [NSAttributedString.Key: Any] = [
            .font: activeFont,
            .foregroundColor: theme.rulerActiveText
        ]

        var glyphIndex = visibleGlyphRange.location
        let maxGlyphIndex = NSMaxRange(visibleGlyphRange)

        while glyphIndex < maxGlyphIndex {
            let charIndex = layoutManager.characterIndexForGlyph(at: glyphIndex)
            let lineNum = lineNumber(for: charIndex)

            var lineRange = NSRange()
            let lineRect = layoutManager.lineFragmentRect(forGlyphAt: glyphIndex, effectiveRange: &lineRange)

            let y = textView.textContainerOrigin.y + lineRect.origin.y - visibleRect.origin.y

            let isCurrent = (lineNum == currentLine)
            let str = "\(lineNum)" as NSString
            let attrs = isCurrent ? activeAttributes : normalAttributes
            let strSize = str.size(withAttributes: attrs)

            let x = bounds.width - strSize.width - 8.0
            let drawPoint = NSPoint(x: x, y: y + (lineRect.height - strSize.height) / 2.0)

            str.draw(at: drawPoint, withAttributes: attrs)

            glyphIndex = NSMaxRange(lineRange)
        }

        if content.length == 0 {
            let str = "1" as NSString
            let attrs = activeAttributes
            let strSize = str.size(withAttributes: attrs)
            let x = bounds.width - strSize.width - 8.0
            let drawPoint = NSPoint(x: x, y: textView.textContainerOrigin.y + 8.0)
            str.draw(at: drawPoint, withAttributes: attrs)
        }
    }
}
