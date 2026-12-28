import AppKit

private final class JSONArrayCellView: NSTableCellView {
    let actionButton = NSButton()
    var onNavigate: (() -> Void)?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        actionButton.translatesAutoresizingMaskIntoConstraints = false
        actionButton.isBordered = false
        actionButton.wantsLayer = true
        actionButton.layer?.cornerRadius = 4
        actionButton.alignment = .left
        actionButton.target = self
        actionButton.action = #selector(buttonClicked)
        addSubview(actionButton)

        NSLayoutConstraint.activate([
            actionButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            actionButton.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -4),
            actionButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            actionButton.heightAnchor.constraint(equalToConstant: 20)
        ])
    }

    func configure(itemsCount: Int, font: NSFont, accentColor: NSColor, mutedColor: NSColor, isDark: Bool) {
        if itemsCount == 0 {
            actionButton.title = " [] (0) "
            actionButton.font = font
            actionButton.contentTintColor = mutedColor
            actionButton.attributedTitle = NSAttributedString(
                string: " [] (0) ",
                attributes: [
                    .font: font,
                    .foregroundColor: mutedColor
                ]
            )
            actionButton.layer?.backgroundColor = NSColor.clear.cgColor
            actionButton.isEnabled = false
            actionButton.toolTip = "Empty array"
        } else {
            let label = itemsCount == 1 ? "item" : "items"
            let title = " [\(itemsCount) \(label)] ▸ "
            let boldFont = NSFontManager.shared.convert(font, toHaveTrait: .boldFontMask)
            actionButton.attributedTitle = NSAttributedString(
                string: title,
                attributes: [
                    .font: boldFont,
                    .foregroundColor: accentColor
                ]
            )
            actionButton.layer?.backgroundColor = accentColor.withAlphaComponent(isDark ? 0.16 : 0.11).cgColor
            actionButton.isEnabled = true
            actionButton.toolTip = "Click to open sub-table (\(itemsCount) \(label))"
        }
    }

    @objc private func buttonClicked() {
        onNavigate?()
    }
}

private final class JSONTextCellView: NSTableCellView {
    let label = NSTextField(labelWithString: "")

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        label.translatesAutoresizingMaskIntoConstraints = false
        label.lineBreakMode = .byTruncatingTail
        label.maximumNumberOfLines = 1
        label.isEditable = false
        label.isSelectable = false
        label.isBordered = false
        label.backgroundColor = .clear
        addSubview(label)

        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 6),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
            label.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
}

private final class ContextTableView: NSTableView {
    var onContextMenu: ((Int, Int) -> NSMenu?)?

    override func menu(for event: NSEvent) -> NSMenu? {
        let point = convert(event.locationInWindow, from: nil)
        let r = row(at: point)
        let c = column(at: point)
        if r >= 0 {
            selectRowIndexes(IndexSet(integer: r), byExtendingSelection: false)
            return onContextMenu?(r, c)
        }
        return nil
    }
}

final class JSONTableView: NSView, NSTableViewDataSource, NSTableViewDelegate, NSSearchFieldDelegate {
    var onRequestTextView: (() -> Void)?
    var onExportExcel: (() -> Void)?

    private var navigationStack: [JSONTableLevel] = []
    private var displayedRows: [JSONTableRow] = []
    private var filterText: String = ""
    private var sortColumnKey: String? = nil
    private var sortAscending: Bool = true

    public var currentFontSize: CGFloat = 12.0 {
        didSet {
            reloadTableAppearance()
        }
    }

    // Top bar UI
    private let navBarView = NSView()
    private let backButton = NSButton()
    private let breadcrumbScrollView = NSScrollView()
    private let breadcrumbStack = NSStackView()
    private let infoLabel = NSTextField(labelWithString: "")
    private let searchField = NSSearchField()
    private let exportButton = NSButton()

    // Table UI
    private let tableScrollView = NSScrollView()
    private let tableView = ContextTableView()

    // Empty / Error overlay
    private let messageContainer = NSView()
    private let messageTitleLabel = NSTextField(labelWithString: "")
    private let messageDetailLabel = NSTextField(wrappingLabelWithString: "")
    private let switchToTextButton = NSButton(title: "Switch to Text View", target: nil, action: nil)

    private let rowIndexColumnId = NSUserInterfaceItemIdentifier("__row_index__")

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupViews()
        applyTheme()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        applyTheme()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupViews() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleThemeOrFontDidChange(_:)),
            name: .appThemeDidChange,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleThemeOrFontDidChange(_:)),
            name: .editorFontStyleDidChange,
            object: nil
        )

        // 1. Navigation / Breadcrumb Bar
        navBarView.translatesAutoresizingMaskIntoConstraints = false
        navBarView.wantsLayer = true
        addSubview(navBarView)

        backButton.title = "← Back"
        backButton.bezelStyle = .rounded
        backButton.controlSize = .small
        backButton.target = self
        backButton.action = #selector(goBack)
        backButton.isEnabled = false
        backButton.translatesAutoresizingMaskIntoConstraints = false
        navBarView.addSubview(backButton)

        breadcrumbScrollView.translatesAutoresizingMaskIntoConstraints = false
        breadcrumbScrollView.hasVerticalScroller = false
        breadcrumbScrollView.hasHorizontalScroller = false
        breadcrumbScrollView.drawsBackground = false
        navBarView.addSubview(breadcrumbScrollView)

        breadcrumbStack.orientation = .horizontal
        breadcrumbStack.spacing = 4
        breadcrumbStack.alignment = .centerY
        breadcrumbStack.translatesAutoresizingMaskIntoConstraints = false
        breadcrumbScrollView.documentView = breadcrumbStack

        infoLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular)
        infoLabel.textColor = .secondaryLabelColor
        infoLabel.alignment = .right
        infoLabel.translatesAutoresizingMaskIntoConstraints = false
        infoLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        navBarView.addSubview(infoLabel)

        searchField.placeholderString = "Filter rows..."
        searchField.controlSize = .small
        searchField.font = NSFont.systemFont(ofSize: 11)
        searchField.delegate = self
        searchField.translatesAutoresizingMaskIntoConstraints = false
        navBarView.addSubview(searchField)

        exportButton.title = "Export .xlsx"
        exportButton.bezelStyle = .rounded
        exportButton.controlSize = .small
        exportButton.toolTip = "Export currently displayed table to Excel (.xlsx)"
        exportButton.target = self
        exportButton.action = #selector(exportClicked)
        exportButton.translatesAutoresizingMaskIntoConstraints = false
        navBarView.addSubview(exportButton)

        // 2. Table ScrollView + NSTableView
        tableScrollView.translatesAutoresizingMaskIntoConstraints = false
        tableScrollView.hasVerticalScroller = true
        tableScrollView.hasHorizontalScroller = true
        tableScrollView.autohidesScrollers = true
        tableScrollView.borderType = .noBorder
        addSubview(tableScrollView)

        tableView.usesAlternatingRowBackgroundColors = true
        tableView.allowsColumnReordering = true
        tableView.allowsColumnResizing = true
        tableView.allowsColumnSelection = false
        tableView.allowsMultipleSelection = false
        tableView.gridStyleMask = [.solidVerticalGridLineMask, .solidHorizontalGridLineMask]
        tableView.rowHeight = 24
        tableView.columnAutoresizingStyle = .noColumnAutoresizing
        tableView.dataSource = self
        tableView.delegate = self
        tableView.target = self
        tableView.doubleAction = #selector(tableDoubleClicked)
        tableView.onContextMenu = { [weak self] row, col in
            return self?.buildContextMenu(row: row, col: col)
        }
        tableScrollView.documentView = tableView

        // 3. Error / Empty Message Overlay
        messageContainer.translatesAutoresizingMaskIntoConstraints = false
        messageContainer.isHidden = true
        addSubview(messageContainer)

        messageTitleLabel.font = NSFont.systemFont(ofSize: 15, weight: .semibold)
        messageTitleLabel.alignment = .center
        messageTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        messageContainer.addSubview(messageTitleLabel)

        messageDetailLabel.font = NSFont.systemFont(ofSize: 12, weight: .regular)
        messageDetailLabel.textColor = .secondaryLabelColor
        messageDetailLabel.alignment = .center
        messageDetailLabel.maximumNumberOfLines = 6
        messageDetailLabel.translatesAutoresizingMaskIntoConstraints = false
        messageContainer.addSubview(messageDetailLabel)

        switchToTextButton.bezelStyle = .rounded
        switchToTextButton.target = self
        switchToTextButton.action = #selector(switchToTextClicked)
        switchToTextButton.translatesAutoresizingMaskIntoConstraints = false
        messageContainer.addSubview(switchToTextButton)

        NSLayoutConstraint.activate([
            navBarView.topAnchor.constraint(equalTo: topAnchor),
            navBarView.leadingAnchor.constraint(equalTo: leadingAnchor),
            navBarView.trailingAnchor.constraint(equalTo: trailingAnchor),
            navBarView.heightAnchor.constraint(equalToConstant: 36),

            backButton.leadingAnchor.constraint(equalTo: navBarView.leadingAnchor, constant: 10),
            backButton.centerYAnchor.constraint(equalTo: navBarView.centerYAnchor),

            breadcrumbScrollView.leadingAnchor.constraint(equalTo: backButton.trailingAnchor, constant: 10),
            breadcrumbScrollView.topAnchor.constraint(equalTo: navBarView.topAnchor),
            breadcrumbScrollView.bottomAnchor.constraint(equalTo: navBarView.bottomAnchor),
            breadcrumbScrollView.trailingAnchor.constraint(equalTo: infoLabel.leadingAnchor, constant: -10),

            breadcrumbStack.leadingAnchor.constraint(equalTo: breadcrumbScrollView.contentView.leadingAnchor),
            breadcrumbStack.centerYAnchor.constraint(equalTo: breadcrumbScrollView.contentView.centerYAnchor),

            infoLabel.trailingAnchor.constraint(equalTo: searchField.leadingAnchor, constant: -10),
            infoLabel.centerYAnchor.constraint(equalTo: navBarView.centerYAnchor),

            searchField.trailingAnchor.constraint(equalTo: exportButton.leadingAnchor, constant: -8),
            searchField.centerYAnchor.constraint(equalTo: navBarView.centerYAnchor),
            searchField.widthAnchor.constraint(equalToConstant: 155),

            exportButton.trailingAnchor.constraint(equalTo: navBarView.trailingAnchor, constant: -10),
            exportButton.centerYAnchor.constraint(equalTo: navBarView.centerYAnchor),

            tableScrollView.topAnchor.constraint(equalTo: navBarView.bottomAnchor),
            tableScrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            tableScrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            tableScrollView.bottomAnchor.constraint(equalTo: bottomAnchor),

            messageContainer.topAnchor.constraint(equalTo: navBarView.bottomAnchor),
            messageContainer.leadingAnchor.constraint(equalTo: leadingAnchor),
            messageContainer.trailingAnchor.constraint(equalTo: trailingAnchor),
            messageContainer.bottomAnchor.constraint(equalTo: bottomAnchor),

            messageTitleLabel.centerXAnchor.constraint(equalTo: messageContainer.centerXAnchor),
            messageTitleLabel.centerYAnchor.constraint(equalTo: messageContainer.centerYAnchor, constant: -36),

            messageDetailLabel.topAnchor.constraint(equalTo: messageTitleLabel.bottomAnchor, constant: 8),
            messageDetailLabel.centerXAnchor.constraint(equalTo: messageContainer.centerXAnchor),
            messageDetailLabel.widthAnchor.constraint(lessThanOrEqualToConstant: 460),

            switchToTextButton.topAnchor.constraint(equalTo: messageDetailLabel.bottomAnchor, constant: 16),
            switchToTextButton.centerXAnchor.constraint(equalTo: messageContainer.centerXAnchor)
        ])
    }

    // MARK: - Loading JSON
    func loadJSON(text: String, rootTitle: String) {
        filterText = ""
        searchField.stringValue = ""
        sortColumnKey = nil
        sortAscending = true
        navigationStack.removeAll()

        switch JSONTableData.parse(jsonString: text) {
        case .success(let tableData):
            let rootLevel = JSONTableLevel(title: rootTitle, data: tableData)
            navigationStack = [rootLevel]
            showCurrentLevel()
        case .failure(let error):
            displayedRows = []
            rebuildTableColumns(columns: [])
            tableView.reloadData()
            updateBreadcrumbs()
            infoLabel.stringValue = "Invalid JSON"
            showMessage(
                title: "Cannot parse JSON",
                detail: error.localizedDescription,
                showSwitchButton: true
            )
        }
    }

    private var currentLevel: JSONTableLevel? {
        return navigationStack.last
    }

    private func showCurrentLevel() {
        guard let level = currentLevel else { return }
        filterText = ""
        searchField.stringValue = ""
        sortColumnKey = nil
        sortAscending = true

        rebuildTableColumns(columns: level.data.columns)
        applyFilterAndSort()
        updateBreadcrumbs()

        if level.data.rows.isEmpty {
            showMessage(
                title: "Empty Array",
                detail: "This JSON array contains 0 items.",
                showSwitchButton: false
            )
        } else {
            hideMessage()
        }
    }

    private func navigateIntoArray(_ items: [Any], columnName: String, rowDisplayNumber: Int) {
        guard !items.isEmpty else { return }
        let subData = JSONTableData.build(from: items)
        let title: String
        if let current = currentLevel, current.data.rows.count == 1 {
            title = columnName
        } else {
            title = "#\(rowDisplayNumber) › \(columnName)"
        }
        navigationStack.append(JSONTableLevel(title: title, data: subData))
        showCurrentLevel()
    }

    @objc func goBack() {
        guard navigationStack.count > 1 else { return }
        navigationStack.removeLast()
        showCurrentLevel()
    }

    @objc private func breadcrumbClicked(_ sender: NSButton) {
        let targetIndex = sender.tag
        guard targetIndex >= 0 && targetIndex < navigationStack.count - 1 else { return }
        navigationStack = Array(navigationStack.prefix(targetIndex + 1))
        showCurrentLevel()
    }

    private func updateBreadcrumbs() {
        backButton.isEnabled = navigationStack.count > 1

        for sub in breadcrumbStack.arrangedSubviews {
            breadcrumbStack.removeArrangedSubview(sub)
            sub.removeFromSuperview()
        }

        let accent = StorageManager.shared.effectiveCursorColor

        for (idx, level) in navigationStack.enumerated() {
            if idx > 0 {
                let sep = NSTextField(labelWithString: "›")
                sep.font = NSFont.systemFont(ofSize: 12, weight: .regular)
                sep.textColor = .tertiaryLabelColor
                breadcrumbStack.addArrangedSubview(sep)
            }

            let isLast = (idx == navigationStack.count - 1)
            let btn = NSButton()
            btn.isBordered = false
            btn.tag = idx
            let title = "\(level.title) (\(level.data.rows.count))"
            let font = NSFont.systemFont(ofSize: 11.5, weight: isLast ? .semibold : .regular)
            let color: NSColor = isLast ? .labelColor : accent
            btn.attributedTitle = NSAttributedString(
                string: title,
                attributes: [
                    .font: font,
                    .foregroundColor: color
                ]
            )
            btn.isEnabled = !isLast
            btn.target = self
            btn.action = #selector(breadcrumbClicked(_:))
            breadcrumbStack.addArrangedSubview(btn)
        }
    }

    // MARK: - Columns, Filtering & Sorting
    private func rebuildTableColumns(columns: [String]) {
        for col in tableView.tableColumns {
            tableView.removeTableColumn(col)
        }

        guard !columns.isEmpty else { return }

        // 1. Row index column (#)
        let indexCol = NSTableColumn(identifier: rowIndexColumnId)
        indexCol.title = "#"
        indexCol.width = 44
        indexCol.minWidth = 36
        indexCol.maxWidth = 80
        indexCol.isEditable = false
        tableView.addTableColumn(indexCol)

        let rows = currentLevel?.data.rows ?? []
        let sampleCount = min(rows.count, 50)
        let measureFont = StorageManager.shared.editorFontStyle.font(ofSize: currentFontSize)
        let headerFont = NSFont.systemFont(ofSize: 12, weight: .semibold)

        // 2. Data columns
        for key in columns {
            let col = NSTableColumn(identifier: NSUserInterfaceItemIdentifier(key))
            col.title = key
            col.isEditable = false
            col.minWidth = 70
            col.maxWidth = 600
            col.sortDescriptorPrototype = NSSortDescriptor(key: key, ascending: true)

            // Estimate smart width from header and sample values
            var bestWidth = (key as NSString).size(withAttributes: [.font: headerFont]).width + 26
            for i in 0..<sampleCount {
                if let val = rows[i].cells[key] {
                    let sampleStr = String(val.displayText.prefix(48))
                    let w = (sampleStr as NSString).size(withAttributes: [.font: measureFont]).width + 22
                    if w > bestWidth {
                        bestWidth = w
                    }
                }
            }
            col.width = min(max(bestWidth, 95), 280)
            tableView.addTableColumn(col)
        }
    }

    private func applyFilterAndSort() {
        guard let level = currentLevel else {
            displayedRows = []
            tableView.reloadData()
            return
        }

        var result = level.data.rows

        let query = filterText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !query.isEmpty {
            result = result.filter { row in
                for (_, val) in row.cells {
                    if val.displayText.lowercased().contains(query) {
                        return true
                    }
                }
                return false
            }
        }

        if let sortKey = sortColumnKey {
            result.sort { lhs, rhs in
                let lVal = lhs.cells[sortKey]
                let rVal = rhs.cells[sortKey]
                let cmp = compareCells(lVal, rVal)
                return sortAscending ? (cmp == .orderedAscending) : (cmp == .orderedDescending)
            }
        }

        displayedRows = result
        tableView.reloadData()

        let totalRows = level.data.rows.count
        let colsCount = level.data.columns.count
        let colText = colsCount == 1 ? "1 col" : "\(colsCount) cols"
        if query.isEmpty {
            let rowText = totalRows == 1 ? "1 row" : "\(totalRows) rows"
            infoLabel.stringValue = "\(rowText) · \(colText)"
        } else {
            infoLabel.stringValue = "\(displayedRows.count) / \(totalRows) rows · \(colText)"
        }
    }

    private func compareCells(_ lhs: JSONCellValue?, _ rhs: JSONCellValue?) -> ComparisonResult {
        switch (lhs, rhs) {
        case (nil, nil): return .orderedSame
        case (nil, _): return .orderedAscending
        case (_, nil): return .orderedDescending
        case (.number(_, let a), .number(_, let b)):
            if a < b { return .orderedAscending }
            if a > b { return .orderedDescending }
            return .orderedSame
        case (.array(let a), .array(let b)):
            if a.count < b.count { return .orderedAscending }
            if a.count > b.count { return .orderedDescending }
            return .orderedSame
        case (let a?, let b?):
            return a.sortKey.localizedStandardCompare(b.sortKey)
        }
    }

    // MARK: - NSTableViewDataSource
    func numberOfRows(in tableView: NSTableView) -> Int {
        return displayedRows.count
    }

    func tableView(_ tableView: NSTableView, sortDescriptorsDidChange oldDescriptors: [NSSortDescriptor]) {
        guard let descriptor = tableView.sortDescriptors.first, let key = descriptor.key else {
            sortColumnKey = nil
            applyFilterAndSort()
            return
        }
        sortColumnKey = key
        sortAscending = descriptor.ascending
        applyFilterAndSort()
    }

    // MARK: - NSTableViewDelegate
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        guard let tableColumn = tableColumn, row >= 0 && row < displayedRows.count else { return nil }

        let storage = StorageManager.shared
        let font = storage.editorFontStyle.font(ofSize: currentFontSize)
        let textColor = storage.effectiveEditorText
        let mutedColor: NSColor = storage.isDocumentDark
            ? NSColor(calibratedWhite: 0.55, alpha: 1.0)
            : NSColor(calibratedWhite: 0.52, alpha: 1.0)

        let rowData = displayedRows[row]

        // Row index column
        if tableColumn.identifier == rowIndexColumnId {
            let cellId = NSUserInterfaceItemIdentifier("RowIndexCell")
            let cell = (tableView.makeView(withIdentifier: cellId, owner: self) as? JSONTextCellView) ?? {
                let v = JSONTextCellView()
                v.identifier = cellId
                return v
            }()
            cell.label.stringValue = "\(rowData.originalIndex + 1)"
            cell.label.font = NSFont.monospacedDigitSystemFont(ofSize: max(10, currentFontSize - 1), weight: .regular)
            cell.label.textColor = mutedColor
            cell.label.alignment = .right
            cell.toolTip = nil
            return cell
        }

        let key = tableColumn.identifier.rawValue
        let value = rowData.cells[key]

        // Array cell -> navigable button pill
        if case .array(let items) = value {
            let cellId = NSUserInterfaceItemIdentifier("JSONArrayCell")
            let cell = (tableView.makeView(withIdentifier: cellId, owner: self) as? JSONArrayCellView) ?? {
                let v = JSONArrayCellView()
                v.identifier = cellId
                return v
            }()
            cell.configure(
                itemsCount: items.count,
                font: font,
                accentColor: storage.effectiveCursorColor,
                mutedColor: mutedColor,
                isDark: storage.isDocumentDark
            )
            let displayNum = rowData.originalIndex + 1
            cell.onNavigate = { [weak self] in
                self?.navigateIntoArray(items, columnName: key, rowDisplayNumber: displayNum)
            }
            return cell
        }

        // Standard scalar / empty object / missing cell
        let cellId = NSUserInterfaceItemIdentifier("JSONTextCell")
        let cell = (tableView.makeView(withIdentifier: cellId, owner: self) as? JSONTextCellView) ?? {
            let v = JSONTextCellView()
            v.identifier = cellId
            return v
        }()

        cell.label.font = font
        cell.label.alignment = .left

        if let val = value {
            cell.label.stringValue = val.displayText
            cell.toolTip = val.displayText
            switch val {
            case .null, .emptyObject:
                cell.label.textColor = mutedColor
            case .bool(let b):
                cell.label.textColor = b
                    ? (storage.isDocumentDark ? NSColor(calibratedRed: 0.35, green: 0.85, blue: 0.58, alpha: 1.0) : NSColor(calibratedRed: 0.08, green: 0.52, blue: 0.28, alpha: 1.0))
                    : (storage.isDocumentDark ? NSColor(calibratedRed: 0.94, green: 0.52, blue: 0.45, alpha: 1.0) : NSColor(calibratedRed: 0.76, green: 0.20, blue: 0.16, alpha: 1.0))
            case .number:
                cell.label.textColor = storage.isDocumentDark
                    ? NSColor(calibratedRed: 0.61, green: 0.86, blue: 0.99, alpha: 1.0)
                    : NSColor(calibratedRed: 0.10, green: 0.38, blue: 0.75, alpha: 1.0)
            case .string:
                cell.label.textColor = textColor
            case .array:
                cell.label.textColor = textColor
            }
        } else {
            cell.label.stringValue = ""
            cell.label.textColor = mutedColor
            cell.toolTip = nil
        }

        return cell
    }

    // MARK: - Double Click & Context Menu
    @objc private func tableDoubleClicked() {
        let row = tableView.clickedRow
        let col = tableView.clickedColumn
        guard row >= 0 && row < displayedRows.count,
              col >= 0 && col < tableView.tableColumns.count else { return }

        let columnId = tableView.tableColumns[col].identifier
        guard columnId != rowIndexColumnId else { return }

        let key = columnId.rawValue
        let rowData = displayedRows[row]
        if case .array(let items) = rowData.cells[key], !items.isEmpty {
            navigateIntoArray(items, columnName: key, rowDisplayNumber: rowData.originalIndex + 1)
        }
    }

    private func buildContextMenu(row: Int, col: Int) -> NSMenu? {
        guard row >= 0 && row < displayedRows.count else { return nil }
        let rowData = displayedRows[row]
        let menu = NSMenu()

        if col >= 0 && col < tableView.tableColumns.count {
            let columnId = tableView.tableColumns[col].identifier
            if columnId != rowIndexColumnId {
                let key = columnId.rawValue
                if let cellVal = rowData.cells[key] {
                    if case .array(let items) = cellVal, !items.isEmpty {
                        let openItem = NSMenuItem(
                            title: "Open Array Sub-Table (\(items.count))",
                            action: #selector(contextOpenArray(_:)),
                            keyEquivalent: ""
                        )
                        openItem.target = self
                        openItem.representedObject = (items, key, rowData.originalIndex + 1)
                        menu.addItem(openItem)
                        menu.addItem(NSMenuItem.separator())
                    }

                    let copyCellItem = NSMenuItem(
                        title: "Copy Cell Value",
                        action: #selector(contextCopyString(_:)),
                        keyEquivalent: ""
                    )
                    copyCellItem.target = self
                    copyCellItem.representedObject = cellVal.displayText
                    menu.addItem(copyCellItem)
                }
            }
        }

        let copyRowItem = NSMenuItem(
            title: "Copy Row as JSON",
            action: #selector(contextCopyRowJSON(_:)),
            keyEquivalent: ""
        )
        copyRowItem.target = self
        copyRowItem.representedObject = rowData.rawValue
        menu.addItem(copyRowItem)

        return menu
    }

    @objc private func contextOpenArray(_ sender: NSMenuItem) {
        guard let payload = sender.representedObject as? ([Any], String, Int) else { return }
        navigateIntoArray(payload.0, columnName: payload.1, rowDisplayNumber: payload.2)
    }

    @objc private func contextCopyString(_ sender: NSMenuItem) {
        guard let text = sender.representedObject as? String else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }

    @objc private func contextCopyRowJSON(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject else { return }
        if JSONSerialization.isValidJSONObject(raw),
           let data = try? JSONSerialization.data(withJSONObject: raw, options: [.prettyPrinted, .sortedKeys]),
           let jsonStr = String(data: data, encoding: .utf8) {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(jsonStr, forType: .string)
        } else {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(String(describing: raw), forType: .string)
        }
    }

    // MARK: - SearchField Delegate
    func controlTextDidChange(_ obj: Notification) {
        filterText = searchField.stringValue
        applyFilterAndSort()
    }

    // MARK: - Message Overlay
    private func showMessage(title: String, detail: String, showSwitchButton: Bool) {
        messageTitleLabel.stringValue = title
        messageDetailLabel.stringValue = detail
        switchToTextButton.isHidden = !showSwitchButton
        messageContainer.isHidden = false
        tableScrollView.isHidden = true
    }

    private func hideMessage() {
        messageContainer.isHidden = true
        tableScrollView.isHidden = false
    }

    @objc private func switchToTextClicked() {
        onRequestTextView?()
    }

    @objc private func exportClicked() {
        onExportExcel?()
    }

    /// Returns the exact table currently being visualized (active sub-table level, filtered & sorted rows).
    func currentExportSnapshot() -> (title: String, columns: [String], rows: [JSONTableRow])? {
        guard let level = currentLevel, !level.data.columns.isEmpty else { return nil }
        return (title: level.title, columns: level.data.columns, rows: displayedRows)
    }

    // MARK: - Theme & Appearance
    @objc private func handleThemeOrFontDidChange(_ notification: Notification) {
        applyTheme()
        reloadTableAppearance()
        updateBreadcrumbs()
    }

    private func applyTheme() {
        let storage = StorageManager.shared
        let theme = storage.appTheme
        navBarView.layer?.backgroundColor = theme.panelBackground.cgColor
        tableScrollView.backgroundColor = storage.effectiveEditorBackground
        tableView.backgroundColor = storage.effectiveEditorBackground
        messageTitleLabel.textColor = storage.effectiveEditorText
        needsDisplay = true
    }

    private func reloadTableAppearance() {
        tableView.rowHeight = max(22, currentFontSize + 11)
        tableView.reloadData()
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let drawRect = bounds.intersection(dirtyRect)
        if drawRect.isEmpty { return }

        StorageManager.shared.effectiveEditorBackground.setFill()
        drawRect.fill()

        // Subtle separator below navBarView
        let sepY = bounds.height - 36
        if sepY >= 0 {
            let sepRect = NSRect(x: 0, y: sepY, width: bounds.width, height: 1)
            StorageManager.shared.appTheme.separatorLine.setFill()
            sepRect.fill()
        }
    }
}
