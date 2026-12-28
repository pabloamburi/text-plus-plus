import AppKit

final class TabItemView: NSView {
    let document: DocumentItem
    let index: Int
    var isSelected: Bool {
        didSet {
            updateAppearance()
        }
    }

    var onSelect: ((Int) -> Void)?
    var onClose: ((Int) -> Void)?
    var onRename: ((Int) -> Void)?
    var onCloseOthers: ((Int) -> Void)?
    var onRevealInFinder: ((Int) -> Void)?
    var onCopyPath: ((Int) -> Void)?

    private let titleLabel = NSTextField(labelWithString: "")
    private let iconImageView = NSImageView()
    private let dirtyIndicator = NSTextField(labelWithString: "●")
    private let closeButton = NSButton()

    init(document: DocumentItem, index: Int, isSelected: Bool) {
        self.document = document
        self.index = index
        self.isSelected = isSelected
        super.init(frame: .zero)
        setupViews(document: document)
        updateAppearance()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews(document: DocumentItem) {
        wantsLayer = true
        layer?.cornerRadius = 4
        layer?.masksToBounds = true

        // Document icon
        if #available(macOS 11.0, *), let img = NSImage(systemSymbolName: "doc.text", accessibilityDescription: nil) {
            iconImageView.image = img
            iconImageView.contentTintColor = .secondaryLabelColor
        }
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(iconImageView)

        // Title
        titleLabel.stringValue = document.title
        titleLabel.font = NSFont.systemFont(ofSize: 12, weight: isSelected ? .semibold : .regular)
        titleLabel.textColor = isSelected ? .labelColor : .secondaryLabelColor
        titleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)

        // Dirty indicator
        dirtyIndicator.font = NSFont.systemFont(ofSize: 8)
        dirtyIndicator.textColor = .secondaryLabelColor
        dirtyIndicator.isHidden = !document.isDirty
        dirtyIndicator.translatesAutoresizingMaskIntoConstraints = false
        addSubview(dirtyIndicator)

        // Close button
        closeButton.title = "×"
        closeButton.isBordered = false
        closeButton.font = NSFont.systemFont(ofSize: 14, weight: .bold)
        closeButton.contentTintColor = .secondaryLabelColor
        closeButton.target = self
        closeButton.action = #selector(closeClicked)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(closeButton)

        NSLayoutConstraint.activate([
            widthAnchor.constraint(greaterThanOrEqualToConstant: 110),
            widthAnchor.constraint(lessThanOrEqualToConstant: 200),
            heightAnchor.constraint(equalToConstant: 28),

            iconImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            iconImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 14),
            iconImageView.heightAnchor.constraint(equalToConstant: 14),

            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 6),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),

            dirtyIndicator.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 4),
            dirtyIndicator.centerYAnchor.constraint(equalTo: centerYAnchor),

            closeButton.leadingAnchor.constraint(equalTo: dirtyIndicator.trailingAnchor, constant: 4),
            closeButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
            closeButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            closeButton.widthAnchor.constraint(equalToConstant: 16),
            closeButton.heightAnchor.constraint(equalToConstant: 16)
        ])

        titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    }

    func updateAppearance() {
        let theme = StorageManager.shared.appTheme
        if isSelected {
            layer?.backgroundColor = theme.activeTabBackground.cgColor
            titleLabel.textColor = theme.editorText
            titleLabel.font = NSFont.systemFont(ofSize: 12, weight: .semibold)
            dirtyIndicator.textColor = theme.cursorColor
        } else {
            layer?.backgroundColor = theme.inactiveTabBackground.cgColor
            titleLabel.textColor = .secondaryLabelColor
            titleLabel.font = NSFont.systemFont(ofSize: 12, weight: .regular)
            dirtyIndicator.textColor = .secondaryLabelColor
        }
    }

    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2 {
            onRename?(index)
        } else {
            onSelect?(index)
        }
    }

    override func menu(for event: NSEvent) -> NSMenu? {
        onSelect?(index)

        let menu = NSMenu()

        let renameItem = NSMenuItem(title: "Rename...", action: #selector(renameClicked), keyEquivalent: "")
        renameItem.target = self
        menu.addItem(renameItem)

        menu.addItem(NSMenuItem.separator())

        let closeItem = NSMenuItem(title: "Close Tab", action: #selector(closeClicked), keyEquivalent: "")
        closeItem.target = self
        menu.addItem(closeItem)

        let closeOthersItem = NSMenuItem(title: "Close Other Tabs", action: #selector(closeOthersClicked), keyEquivalent: "")
        closeOthersItem.target = self
        menu.addItem(closeOthersItem)

        if document.fileURL != nil {
            menu.addItem(NSMenuItem.separator())

            let revealItem = NSMenuItem(title: "Reveal in Finder", action: #selector(revealInFinderClicked), keyEquivalent: "")
            revealItem.target = self
            menu.addItem(revealItem)

            let copyPathItem = NSMenuItem(title: "Copy Full Path", action: #selector(copyPathClicked), keyEquivalent: "")
            copyPathItem.target = self
            menu.addItem(copyPathItem)
        }

        return menu
    }

    @objc private func renameClicked() {
        onRename?(index)
    }

    @objc private func closeClicked() {
        onClose?(index)
    }

    @objc private func closeOthersClicked() {
        onCloseOthers?(index)
    }

    @objc private func revealInFinderClicked() {
        onRevealInFinder?(index)
    }

    @objc private func copyPathClicked() {
        onCopyPath?(index)
    }
}

final class TabBarView: NSView {
    var onSelectTab: ((Int) -> Void)?
    var onCloseTab: ((Int) -> Void)?
    var onRenameTab: ((Int) -> Void)?
    var onCloseOtherTabs: ((Int) -> Void)?
    var onNewTab: (() -> Void)?
    var onToggleJSONTable: (() -> Void)?
    var onFileDropped: (([URL]) -> Void)?

    private let scrollView = NSScrollView()
    private let stackView = NSStackView()
    private let jsonTableButton = NSButton()
    private var jsonButtonWidthConstraint: NSLayoutConstraint!
    private var isJSONButtonVisible: Bool = false
    private var isJSONTableActive: Bool = false
    private let newTabButton = NSButton()
    private var currentDocuments: [DocumentItem] = []

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.masksToBounds = true
        layer?.backgroundColor = StorageManager.shared.appTheme.panelBackground.cgColor
        layer?.zPosition = 100
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        wantsLayer = true
        layer?.masksToBounds = true
        layer?.backgroundColor = StorageManager.shared.appTheme.panelBackground.cgColor
        layer?.zPosition = 100
        setupViews()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupViews() {
        registerForDraggedTypes([.fileURL])

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleThemeDidChange(_:)),
            name: .appThemeDidChange,
            object: nil
        )

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.hasVerticalScroller = false
        scrollView.hasHorizontalScroller = false
        scrollView.drawsBackground = false
        addSubview(scrollView)

        stackView.orientation = .horizontal
        stackView.spacing = 2
        stackView.alignment = .centerY
        stackView.translatesAutoresizingMaskIntoConstraints = false

        scrollView.documentView = stackView

        // JSON Table View Toggle Button (shown only for JSON documents)
        jsonTableButton.isBordered = false
        jsonTableButton.wantsLayer = true
        jsonTableButton.layer?.cornerRadius = 5
        jsonTableButton.target = self
        jsonTableButton.action = #selector(jsonTableToggleClicked)
        jsonTableButton.isHidden = true
        jsonTableButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(jsonTableButton)

        // New Tab Button (+)
        newTabButton.title = "+"
        newTabButton.isBordered = false
        newTabButton.font = NSFont.systemFont(ofSize: 16, weight: .semibold)
        newTabButton.contentTintColor = .secondaryLabelColor
        newTabButton.toolTip = "New tab"
        newTabButton.target = self
        newTabButton.action = #selector(newTabClicked)
        newTabButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(newTabButton)

        jsonButtonWidthConstraint = jsonTableButton.widthAnchor.constraint(equalToConstant: 0)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 34),

            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 6),
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor),
            scrollView.trailingAnchor.constraint(equalTo: jsonTableButton.leadingAnchor, constant: -6),

            jsonTableButton.trailingAnchor.constraint(equalTo: newTabButton.leadingAnchor, constant: -6),
            jsonTableButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            jsonTableButton.heightAnchor.constraint(equalToConstant: 22),
            jsonButtonWidthConstraint,

            newTabButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            newTabButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            newTabButton.widthAnchor.constraint(equalToConstant: 24),
            newTabButton.heightAnchor.constraint(equalToConstant: 24),

            stackView.leadingAnchor.constraint(equalTo: scrollView.contentView.leadingAnchor),
            stackView.topAnchor.constraint(equalTo: scrollView.contentView.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: scrollView.contentView.bottomAnchor)
        ])
    }

    func updateJSONToggle(isVisible: Bool, isTableActive: Bool) {
        self.isJSONButtonVisible = isVisible
        self.isJSONTableActive = isTableActive
        jsonTableButton.isHidden = !isVisible
        jsonButtonWidthConstraint.constant = isVisible ? 86 : 0
        styleJSONToggleButton()
    }

    private func styleJSONToggleButton() {
        let storage = StorageManager.shared
        let accent = storage.appTheme.cursorColor
        let title = isJSONTableActive ? "≡ Text" : "⊞ Table"
        let font = NSFont.systemFont(ofSize: 11.5, weight: .semibold)
        let textColor: NSColor = isJSONTableActive ? .white : accent
        let bgColor: NSColor = isJSONTableActive
            ? accent
            : accent.withAlphaComponent(storage.appTheme == .dark ? 0.16 : 0.12)

        jsonTableButton.attributedTitle = NSAttributedString(
            string: title,
            attributes: [
                .font: font,
                .foregroundColor: textColor
            ]
        )
        jsonTableButton.layer?.backgroundColor = bgColor.cgColor
        jsonTableButton.toolTip = isJSONTableActive
            ? "Switch back to JSON text editor (Cmd+Opt+J)"
            : "View JSON as interactive table (Cmd+Opt+J)"
    }

    @objc private func handleThemeDidChange(_ notification: Notification) {
        layer?.backgroundColor = StorageManager.shared.appTheme.panelBackground.cgColor
        for case let tab as TabItemView in stackView.arrangedSubviews {
            tab.updateAppearance()
        }
        styleJSONToggleButton()
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let drawRect = bounds.intersection(dirtyRect)
        if drawRect.isEmpty { return }

        let theme = StorageManager.shared.appTheme
        theme.panelBackground.setFill()
        drawRect.fill()

        // 1px bottom separator line
        let sepRect = NSRect(x: 0, y: 0, width: bounds.width, height: 1)
        theme.separatorLine.setFill()
        sepRect.fill()
    }

    func updateTabs(documents: [DocumentItem], selectedIndex: Int) {
        self.currentDocuments = documents

        // Clear old tabs
        for sub in stackView.arrangedSubviews {
            stackView.removeArrangedSubview(sub)
            sub.removeFromSuperview()
        }

        // Add tabs
        for (i, doc) in documents.enumerated() {
            let isSelected = (i == selectedIndex)
            let tab = TabItemView(document: doc, index: i, isSelected: isSelected)
            tab.onSelect = { [weak self] idx in
                self?.onSelectTab?(idx)
            }
            tab.onClose = { [weak self] idx in
                self?.onCloseTab?(idx)
            }
            tab.onRename = { [weak self] idx in
                self?.onRenameTab?(idx)
            }
            tab.onCloseOthers = { [weak self] idx in
                self?.onCloseOtherTabs?(idx)
            }
            tab.onRevealInFinder = { [weak self] idx in
                guard let self = self, idx < self.currentDocuments.count, let url = self.currentDocuments[idx].fileURL else { return }
                NSWorkspace.shared.activateFileViewerSelecting([url])
            }
            tab.onCopyPath = { [weak self] idx in
                guard let self = self, idx < self.currentDocuments.count, let url = self.currentDocuments[idx].fileURL else { return }
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(url.path, forType: .string)
            }
            stackView.addArrangedSubview(tab)
        }

        needsDisplay = true
    }

    @objc private func newTabClicked() {
        onNewTab?()
    }

    @objc private func jsonTableToggleClicked() {
        onToggleJSONTable?()
    }

    // MARK: - Drag & Drop Handling
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        let pboard = sender.draggingPasteboard
        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL], !urls.isEmpty {
            return .copy
        }
        return []
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        let pboard = sender.draggingPasteboard
        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL], !urls.isEmpty {
            return .copy
        }
        return []
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let pboard = sender.draggingPasteboard
        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL], !urls.isEmpty {
            onFileDropped?(urls)
            return true
        }
        return false
    }
}
