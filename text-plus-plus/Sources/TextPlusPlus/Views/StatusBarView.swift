import AppKit

final class StatusBarView: NSView {
    private let cursorLabel = NSTextField(labelWithString: "Ln 1, Col 1")
    private let statsLabel = NSTextField(labelWithString: "1 line  •  0 words  •  0 chars")
    private let encodingLabel = NSTextField(labelWithString: "UTF-8  •  Spaces: 4")

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupViews() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleThemeDidChange(_:)),
            name: .appThemeDidChange,
            object: nil
        )

        let labels = [cursorLabel, statsLabel, encodingLabel]
        let font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular)

        for label in labels {
            label.translatesAutoresizingMaskIntoConstraints = false
            label.font = font
            label.textColor = .secondaryLabelColor
            label.isEditable = false
            label.isSelectable = false
            label.isBordered = false
            label.backgroundColor = .clear
            addSubview(label)
        }

        NSLayoutConstraint.activate([
            cursorLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            cursorLabel.centerYAnchor.constraint(equalTo: centerYAnchor),

            statsLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            statsLabel.centerYAnchor.constraint(equalTo: centerYAnchor),

            encodingLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            encodingLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    @objc private func handleThemeDidChange(_ notification: Notification) {
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        // CRITICAL: NEVER draw outside bounds! dirtyRect can be the whole window.
        let drawRect = bounds.intersection(dirtyRect)
        if drawRect.isEmpty { return }

        let theme = StorageManager.shared.appTheme
        theme.panelBackground.setFill()
        drawRect.fill()

        let separatorRect = NSRect(x: 0, y: bounds.height - 1, width: bounds.width, height: 1)
        theme.separatorLine.setFill()
        separatorRect.fill()
    }

    func update(with stats: EditorStats) {
        if stats.selectedCharacters > 0 {
            cursorLabel.stringValue = "Ln \(stats.line), Col \(stats.column) (\(stats.selectedCharacters) sel)"
        } else {
            cursorLabel.stringValue = "Ln \(stats.line), Col \(stats.column)"
        }

        let lineText = stats.totalLines == 1 ? "1 line" : "\(stats.totalLines) lines"
        let wordText = stats.wordCount == 1 ? "1 word" : "\(stats.wordCount) words"
        let charText = stats.characterCount == 1 ? "1 char" : "\(stats.characterCount) chars"
        statsLabel.stringValue = "\(lineText)  •  \(wordText)  •  \(charText)"
    }

    func updateLanguage(_ language: SyntaxLanguage) {
        encodingLabel.stringValue = "\(language.rawValue)  •  UTF-8  •  Spaces: 4"
    }
}
