import AppKit

private extension NSPasteboard.PasteboardType {
    static let tabReorder = NSPasteboard.PasteboardType("com.blyt.textplusplus.tab-reorder")
}

final class TabItemView: NSView, NSDraggingSource {
    let document: DocumentItem
    let index: Int
    var isSelected: Bool {
        didSet {
            updateAppearance()
        }
    }
    var isDropNeighborHighlighted: Bool = false {
        didSet {
            if oldValue != isDropNeighborHighlighted {
                updateAppearance()
            }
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
    private var mouseDownEvent: NSEvent?
    private var didStartDrag: Bool = false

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
        let baseBg: NSColor = isSelected ? theme.activeTabBackground : theme.inactiveTabBackground

        if isDropNeighborHighlighted {
            let blendFraction: CGFloat = (theme == .dark) ? 0.24 : 0.18
            let tinted = baseBg.blended(withFraction: blendFraction, of: theme.cursorColor) ?? baseBg
            layer?.backgroundColor = tinted.cgColor
            layer?.borderWidth = 1.0
            layer?.borderColor = theme.cursorColor.withAlphaComponent(theme == .dark ? 0.65 : 0.50).cgColor
        } else {
            layer?.backgroundColor = baseBg.cgColor
            layer?.borderWidth = 0.0
            layer?.borderColor = nil
        }

        if isSelected {
            titleLabel.textColor = theme.editorText
            titleLabel.font = NSFont.systemFont(ofSize: 12, weight: .semibold)
            dirtyIndicator.textColor = theme.cursorColor
        } else {
            titleLabel.textColor = .secondaryLabelColor
            titleLabel.font = NSFont.systemFont(ofSize: 12, weight: .regular)
            dirtyIndicator.textColor = .secondaryLabelColor
        }
    }

    func setVisualOffset(_ dx: CGFloat, animated: Bool) {
        guard let layer = self.layer else { return }
        let targetTransform = CATransform3DMakeTranslation(dx, 0, 0)
        if animated {
            let anim = CABasicAnimation(keyPath: "transform")
            anim.fromValue = layer.presentation()?.transform ?? layer.transform
            anim.toValue = targetTransform
            anim.duration = 0.18
            anim.timingFunction = CAMediaTimingFunction(controlPoints: 0.22, 1.0, 0.36, 1.0)
            layer.add(anim, forKey: "tabNudge")
        } else {
            layer.removeAnimation(forKey: "tabNudge")
        }
        layer.transform = targetTransform
    }

    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2 {
            mouseDownEvent = nil
            didStartDrag = false
            onRename?(index)
        } else {
            mouseDownEvent = event
            didStartDrag = false
        }
    }

    override func mouseDragged(with event: NSEvent) {
        guard !didStartDrag, let downEvent = mouseDownEvent else { return }
        let dx = event.locationInWindow.x - downEvent.locationInWindow.x
        let dy = event.locationInWindow.y - downEvent.locationInWindow.y
        guard hypot(dx, dy) >= 5.0 else { return }

        didStartDrag = true

        let pbItem = NSPasteboardItem()
        pbItem.setString("\(index)", forType: .tabReorder)

        let draggingItem = NSDraggingItem(pasteboardWriter: pbItem)
        let snapshot = makeSnapshotImage()
        draggingItem.setDraggingFrame(bounds, contents: snapshot)

        alphaValue = 0.35
        beginDraggingSession(with: [draggingItem], event: downEvent, source: self)
    }

    override func mouseUp(with event: NSEvent) {
        if !didStartDrag && mouseDownEvent != nil && event.clickCount == 1 {
            onSelect?(index)
        }
        mouseDownEvent = nil
        didStartDrag = false
    }

    private func makeSnapshotImage() -> NSImage {
        let image = NSImage(size: bounds.size)
        if let rep = bitmapImageRepForCachingDisplay(in: bounds) {
            cacheDisplay(in: bounds, to: rep)
            image.addRepresentation(rep)
        }
        return image
    }

    // MARK: - NSDraggingSource
    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        return context == .withinApplication ? .move : []
    }

    func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) {
        alphaValue = 1.0
        didStartDrag = false
        mouseDownEvent = nil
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
    var onMoveTab: ((Int, Int) -> Void)?
    var onNewTab: (() -> Void)?
    var onToggleJSONTable: (() -> Void)?
    var onFileDropped: (([URL]) -> Void)?

    private let scrollView = NSScrollView()
    private let stackView = NSStackView()
    private let dropIndicatorView = NSView()
    private var currentDropSlot: Int? = nil
    private var pendingPreviousVisualX: [UUID: CGFloat] = [:]
    private var pendingDroppedDocumentID: UUID? = nil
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
        registerForDraggedTypes([.fileURL, .tabReorder])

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

        // Vertical drop insertion indicator for tab reordering (bright + subtle glow)
        dropIndicatorView.wantsLayer = true
        dropIndicatorView.layer?.cornerRadius = 1.75
        dropIndicatorView.layer?.masksToBounds = false
        dropIndicatorView.layer?.zPosition = 200
        dropIndicatorView.isHidden = true
        styleDropIndicator()
        addSubview(dropIndicatorView)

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

    private func styleDropIndicator() {
        let theme = StorageManager.shared.appTheme
        let indicatorColor: NSColor
        if theme == .dark {
            // Bright high-contrast luminous cyan-white on dark backgrounds
            indicatorColor = NSColor(calibratedRed: 0.62, green: 0.91, blue: 1.0, alpha: 1.0)
        } else {
            indicatorColor = theme.cursorColor
        }
        dropIndicatorView.layer?.backgroundColor = indicatorColor.cgColor
        dropIndicatorView.layer?.shadowColor = indicatorColor.cgColor
        dropIndicatorView.layer?.shadowOpacity = (theme == .dark) ? 0.85 : 0.55
        dropIndicatorView.layer?.shadowRadius = 4.0
        dropIndicatorView.layer?.shadowOffset = .zero
    }

    @objc private func handleThemeDidChange(_ notification: Notification) {
        layer?.backgroundColor = StorageManager.shared.appTheme.panelBackground.cgColor
        styleDropIndicator()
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
        var newTabs: [TabItemView] = []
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
            newTabs.append(tab)
        }

        // Smooth FLIP slide animation when a tab was just dropped to reorder
        if !pendingPreviousVisualX.isEmpty {
            let prevMap = pendingPreviousVisualX
            let droppedID = pendingDroppedDocumentID
            pendingPreviousVisualX = [:]
            pendingDroppedDocumentID = nil

            layoutSubtreeIfNeeded()

            for tab in newTabs {
                guard let oldX = prevMap[tab.document.id], let layer = tab.layer else { continue }
                let dx = oldX - tab.frame.origin.x
                let isDropped = (tab.document.id == droppedID)

                if abs(dx) > 0.5 || isDropped {
                    let fromTransform = CATransform3DMakeTranslation(dx, 0, 0)
                    let anim = CABasicAnimation(keyPath: "transform")
                    anim.fromValue = fromTransform
                    anim.toValue = CATransform3DIdentity
                    anim.duration = isDropped ? 0.24 : 0.28
                    anim.timingFunction = CAMediaTimingFunction(controlPoints: 0.22, 1.0, 0.36, 1.0)
                    layer.transform = CATransform3DIdentity
                    layer.add(anim, forKey: "tabReorderSlide")

                    if isDropped {
                        let fade = CABasicAnimation(keyPath: "opacity")
                        fade.fromValue = 0.65
                        fade.toValue = 1.0
                        fade.duration = 0.22
                        fade.timingFunction = CAMediaTimingFunction(name: .easeOut)
                        layer.add(fade, forKey: "tabDropFade")
                    }
                }
            }
        }

        needsDisplay = true
    }

    @objc private func newTabClicked() {
        onNewTab?()
    }

    @objc private func jsonTableToggleClicked() {
        onToggleJSONTable?()
    }

    // MARK: - Drag & Drop Handling (Tab Reordering + External Files)
    private func targetSlot(for draggingLocationInWindow: NSPoint) -> Int {
        let tabs = stackView.arrangedSubviews
        guard !tabs.isEmpty else { return 0 }
        let pointInStack = stackView.convert(draggingLocationInWindow, from: nil)
        for (idx, view) in tabs.enumerated() {
            if pointInStack.x < view.frame.midX {
                return idx
            }
        }
        return tabs.count
    }

    private func clearDropFeedback(animated: Bool) {
        dropIndicatorView.isHidden = true
        currentDropSlot = nil
        for case let tab as TabItemView in stackView.arrangedSubviews {
            tab.isDropNeighborHighlighted = false
            tab.setVisualOffset(0, animated: animated)
        }
    }

    private func updateDropFeedback(for sender: NSDraggingInfo) {
        let tabs = stackView.arrangedSubviews.compactMap { $0 as? TabItemView }
        guard !tabs.isEmpty else {
            clearDropFeedback(animated: false)
            return
        }

        let fromIndex = sender.draggingPasteboard.string(forType: .tabReorder).flatMap { Int($0) }
        let slot = targetSlot(for: sender.draggingLocation)

        // If hovering over the dragged tab's own unchanged slot, clear visual opening
        if let from = fromIndex, (slot == from || slot == from + 1) {
            if currentDropSlot != nil {
                clearDropFeedback(animated: true)
            }
            return
        }

        // Compute bright insertion indicator position
        let xInStack: CGFloat
        if slot == 0 {
            xInStack = tabs[0].frame.minX + 1
        } else if slot >= tabs.count {
            xInStack = tabs[tabs.count - 1].frame.maxX + 1
        } else {
            xInStack = (tabs[slot - 1].frame.maxX + tabs[slot].frame.minX) / 2.0
        }

        let pointInSelf = convert(NSPoint(x: xInStack, y: 0), from: stackView)
        let clampedX = min(max(pointInSelf.x, scrollView.frame.minX + 1), scrollView.frame.maxX - 3.5)
        let targetFrame = NSRect(x: clampedX - 1.75, y: 3, width: 3.5, height: bounds.height - 6)

        styleDropIndicator()
        if dropIndicatorView.isHidden {
            dropIndicatorView.frame = targetFrame
            dropIndicatorView.isHidden = false
        } else if currentDropSlot != slot {
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.12
                ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
                dropIndicatorView.animator().frame = targetFrame
            }
        }

        // Only re-animate neighbor highlights & parting shifts when slot changes
        guard currentDropSlot != slot else { return }
        currentDropSlot = slot

        let leftNeighborIdx: Int? = (slot > 0) ? (slot - 1) : nil
        let rightNeighborIdx: Int? = (slot < tabs.count) ? slot : nil

        for (idx, tab) in tabs.enumerated() {
            let isLeft = (idx == leftNeighborIdx)
            let isRight = (idx == rightNeighborIdx)
            tab.isDropNeighborHighlighted = (isLeft || isRight) && (idx != fromIndex)

            // Smoothly part tabs on either side of the drop slot so the gap visibly opens
            let offset: CGFloat
            if slot == 0 {
                offset = 7.0
            } else if slot >= tabs.count {
                offset = (idx == tabs.count - 1) ? -5.0 : -2.0
            } else if idx < slot {
                offset = (idx == slot - 1) ? -5.0 : -2.0
            } else {
                offset = (idx == slot) ? 6.0 : 4.0
            }
            tab.setVisualOffset(offset, animated: true)
        }
    }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        let pboard = sender.draggingPasteboard
        if pboard.availableType(from: [.tabReorder]) != nil {
            updateDropFeedback(for: sender)
            return .move
        }
        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL], !urls.isEmpty {
            return .copy
        }
        return []
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        let pboard = sender.draggingPasteboard
        if pboard.availableType(from: [.tabReorder]) != nil {
            updateDropFeedback(for: sender)
            return .move
        }
        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL], !urls.isEmpty {
            return .copy
        }
        return []
    }

    override func draggingExited(_ sender: NSDraggingInfo?) {
        clearDropFeedback(animated: true)
    }

    override func draggingEnded(_ sender: NSDraggingInfo) {
        clearDropFeedback(animated: true)
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let pboard = sender.draggingPasteboard

        if pboard.availableType(from: [.tabReorder]) != nil,
           let rawIndex = pboard.string(forType: .tabReorder),
           let fromIndex = Int(rawIndex) {
            let slot = targetSlot(for: sender.draggingLocation)
            if slot == fromIndex || slot == fromIndex + 1 {
                clearDropFeedback(animated: true)
                return true
            }

            // Snapshot each tab's current visual X (including parting offset) for smooth FLIP drop animation
            var visualXMap: [UUID: CGFloat] = [:]
            for case let tab as TabItemView in stackView.arrangedSubviews {
                let tx = tab.layer?.presentation()?.transform.m41 ?? tab.layer?.transform.m41 ?? 0
                visualXMap[tab.document.id] = tab.frame.origin.x + tx
            }
            pendingPreviousVisualX = visualXMap
            if fromIndex >= 0 && fromIndex < currentDocuments.count {
                pendingDroppedDocumentID = currentDocuments[fromIndex].id
            }

            clearDropFeedback(animated: false)
            let toIndex = slot > fromIndex ? slot - 1 : slot
            onMoveTab?(fromIndex, toIndex)
            return true
        }

        clearDropFeedback(animated: false)
        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL], !urls.isEmpty {
            onFileDropped?(urls)
            return true
        }
        return false
    }
}
