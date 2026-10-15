import AppKit

final class FileTreeCellView: NSTableCellView {
    let iconView = NSImageView()
    let nameLabel = NSTextField(labelWithString: "")

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        iconView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(iconView)

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.lineBreakMode = .byTruncatingTail
        nameLabel.font = NSFont.systemFont(ofSize: 12, weight: .regular)
        nameLabel.textColor = .labelColor
        addSubview(nameLabel)

        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 2),
            iconView.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 16),
            iconView.heightAnchor.constraint(equalToConstant: 16),

            nameLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 6),
            nameLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
            nameLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    func configure(with node: FileNode) {
        nameLabel.stringValue = node.name
        toolTip = node.url.path

        if node.isDirectory {
            if #available(macOS 11.0, *), let img = NSImage(systemSymbolName: "folder.fill", accessibilityDescription: nil) {
                iconView.image = img
                iconView.contentTintColor = NSColor.systemTeal
            }
        } else {
            let ext = node.url.pathExtension.lowercased()
            let symbolName: String
            switch ext {
            case "swift", "js", "ts", "py", "c", "cpp", "h", "rb", "sh":
                symbolName = "curlybraces"
            case "json", "yaml", "yml", "toml", "xml":
                symbolName = "doc.plaintext"
            case "md", "markdown":
                symbolName = "text.quote"
            default:
                symbolName = "doc.text"
            }

            if #available(macOS 11.0, *), let img = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil) {
                iconView.image = img
                iconView.contentTintColor = .secondaryLabelColor
            }
        }
    }
}

final class ContextOutlineView: NSOutlineView {
    var onRightClick: ((FileNode?) -> NSMenu?)?

    override func menu(for event: NSEvent) -> NSMenu? {
        let point = convert(event.locationInWindow, from: nil)
        let row = row(at: point)
        if row >= 0 {
            selectRowIndexes(IndexSet(integer: row), byExtendingSelection: false)
            let node = item(atRow: row) as? FileNode
            return onRightClick?(node)
        } else {
            return onRightClick?(nil)
        }
    }
}

final class FileTreeView: NSView, NSOutlineViewDataSource, NSOutlineViewDelegate {
    var onOpenFile: ((URL) -> Void)?
    var onFileDeleted: ((URL) -> Void)?
    var onFileRenamed: ((URL, URL) -> Void)?

    private let scrollView = NSScrollView()
    private let outlineView = ContextOutlineView()
    private var rootNode: FileNode?
    private var expandedFolderPaths: Set<String> = []
    private var isRestoringExpansionState: Bool = false

    var currentRootNode: FileNode? { rootNode }
    var innerOutlineView: NSOutlineView { outlineView }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.drawsBackground = false
        addSubview(scrollView)

        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("TreeCol"))
        column.title = "Files"
        column.resizingMask = .autoresizingMask

        outlineView.addTableColumn(column)
        outlineView.outlineTableColumn = column
        outlineView.headerView = nil
        outlineView.rowHeight = 24
        outlineView.indentationPerLevel = 14
        outlineView.autoresizesOutlineColumn = true
        outlineView.backgroundColor = .clear
        outlineView.dataSource = self
        outlineView.delegate = self
        outlineView.action = #selector(itemClicked)
        outlineView.target = self
        outlineView.doubleAction = #selector(itemDoubleClicked)

        outlineView.onRightClick = { [weak self] node in
            self?.buildContextMenu(for: node)
        }

        scrollView.documentView = outlineView

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    func setRootDirectory(url: URL) {
        let root = FileNode(url: url, isDirectory: true)
        root.reloadChildren()
        self.rootNode = root
        self.expandedFolderPaths = StorageManager.shared.loadExpandedFolders(for: url) ?? []
        outlineView.reloadData()
        restoreExpansionState(for: root)
    }

    func reload() {
        syncCurrentExpandedState()
        rootNode?.reloadChildren()
        outlineView.reloadData()
        if let root = rootNode {
            restoreExpansionState(for: root)
        }
    }

    func relativePath(for node: FileNode) -> String {
        return relativePath(for: node.url)
    }

    func relativePath(for url: URL) -> String {
        guard let root = rootNode else { return url.lastPathComponent }
        let rootPath = root.url.resolvingSymlinksInPath().path
        let itemPath = url.resolvingSymlinksInPath().path
        if itemPath == rootPath {
            return ""
        }
        if itemPath.hasPrefix(rootPath) {
            var rel = String(itemPath.dropFirst(rootPath.count))
            if rel.hasPrefix("/") {
                rel.removeFirst()
            }
            return rel
        }
        return url.lastPathComponent
    }

    private func saveExpansionState() {
        guard let root = rootNode else { return }
        StorageManager.shared.saveExpandedFolders(expandedFolderPaths, for: root.url)
    }

    private func restoreExpansionState(for node: FileNode) {
        isRestoringExpansionState = true
        defer { isRestoringExpansionState = false }
        applyExpansionState(to: node)
    }

    private func applyExpansionState(to node: FileNode) {
        for child in node.children where child.isDirectory {
            let rel = relativePath(for: child)
            if expandedFolderPaths.contains(rel) {
                outlineView.expandItem(child)
                applyExpansionState(to: child)
            } else {
                outlineView.collapseItem(child)
            }
        }
    }

    private func syncCurrentExpandedState() {
        guard let root = rootNode else { return }
        var currentExpanded = Set<String>()
        collectExpandedPaths(from: root, into: &currentExpanded)
        expandedFolderPaths = currentExpanded
        saveExpansionState()
    }

    private func collectExpandedPaths(from node: FileNode, into set: inout Set<String>) {
        for child in node.children where child.isDirectory {
            if outlineView.isItemExpanded(child) {
                set.insert(relativePath(for: child))
                collectExpandedPaths(from: child, into: &set)
            }
        }
    }

    func selectFile(url: URL?, revealParent: Bool = false) {
        guard let url = url, let root = rootNode else {
            outlineView.deselectAll(nil)
            return
        }

        guard let targetNode = root.findNode(for: url) else {
            outlineView.deselectAll(nil)
            return
        }

        if revealParent {
            // Expand parents from top ancestor down to immediate parent
            var ancestors: [URL] = []
            var currentURL = url.deletingLastPathComponent()
            let rootPath = root.url.resolvingSymlinksInPath().path
            while currentURL.resolvingSymlinksInPath().path.count > rootPath.count {
                ancestors.append(currentURL)
                currentURL = currentURL.deletingLastPathComponent()
            }
            ancestors.reverse()

            var didExpandParent = false
            for ancestorURL in ancestors {
                if let parentNode = root.findNode(for: ancestorURL) {
                    if !outlineView.isItemExpanded(parentNode) {
                        outlineView.expandItem(parentNode)
                        let rel = relativePath(for: parentNode)
                        expandedFolderPaths.insert(rel)
                        didExpandParent = true
                    }
                }
            }
            if didExpandParent {
                saveExpansionState()
            }
        } else {
            // If parents are collapsed, do not force-expand them
            var checkURL = url.deletingLastPathComponent()
            let rootPath = root.url.resolvingSymlinksInPath().path
            while checkURL.resolvingSymlinksInPath().path.count > rootPath.count {
                if let parentNode = root.findNode(for: checkURL) {
                    if !outlineView.isItemExpanded(parentNode) {
                        // Parent is collapsed, leave as-is without selecting row
                        return
                    }
                }
                checkURL = checkURL.deletingLastPathComponent()
            }
        }

        let row = outlineView.row(forItem: targetNode)
        if row >= 0 {
            outlineView.selectRowIndexes(IndexSet(integer: row), byExtendingSelection: false)
            outlineView.scrollRowToVisible(row)
        }
    }

    // MARK: - NSOutlineViewDataSource
    func outlineView(_ outlineView: NSOutlineView, numberOfChildrenOfItem item: Any?) -> Int {
        if item == nil {
            return rootNode?.children.count ?? 0
        }
        guard let node = item as? FileNode else { return 0 }
        return node.children.count
    }

    func outlineView(_ outlineView: NSOutlineView, child index: Int, ofItem item: Any?) -> Any {
        if item == nil {
            return rootNode!.children[index]
        }
        let node = item as! FileNode
        return node.children[index]
    }

    func outlineView(_ outlineView: NSOutlineView, isItemExpandable item: Any) -> Bool {
        guard let node = item as? FileNode else { return false }
        return node.isDirectory
    }

    // MARK: - NSOutlineViewDelegate
    func outlineView(_ outlineView: NSOutlineView, viewFor tableColumn: NSTableColumn?, item: Any) -> NSView? {
        guard let node = item as? FileNode else { return nil }

        let cellId = NSUserInterfaceItemIdentifier("FileTreeCell")
        var cell = outlineView.makeView(withIdentifier: cellId, owner: self) as? FileTreeCellView
        if cell == nil {
            cell = FileTreeCellView(frame: .zero)
            cell?.identifier = cellId
        }
        cell?.configure(with: node)
        return cell
    }

    func outlineViewItemDidExpand(_ notification: Notification) {
        guard !isRestoringExpansionState else { return }
        if let node = notification.userInfo?["NSObject"] as? FileNode {
            let rel = relativePath(for: node)
            expandedFolderPaths.insert(rel)
            saveExpansionState()
        }
    }

    func outlineViewItemDidCollapse(_ notification: Notification) {
        guard !isRestoringExpansionState else { return }
        if let node = notification.userInfo?["NSObject"] as? FileNode {
            let rel = relativePath(for: node)
            expandedFolderPaths.remove(rel)
            saveExpansionState()
        }
    }

    @objc private func itemClicked() {
        let row = outlineView.clickedRow
        guard row >= 0, let node = outlineView.item(atRow: row) as? FileNode else { return }

        if node.isDirectory {
            if outlineView.isItemExpanded(node) {
                outlineView.collapseItem(node)
            } else {
                outlineView.expandItem(node)
            }
        } else {
            onOpenFile?(node.url)
        }
    }

    @objc private func itemDoubleClicked() {
        let row = outlineView.clickedRow
        guard row >= 0, let node = outlineView.item(atRow: row) as? FileNode else { return }

        if !node.isDirectory {
            onOpenFile?(node.url)
        }
    }

    // MARK: - Context Menu
    private func buildContextMenu(for node: FileNode?) -> NSMenu {
        let menu = NSMenu()

        let parentDirURL: URL
        if let node = node {
            parentDirURL = node.isDirectory ? node.url : node.url.deletingLastPathComponent()
        } else {
            parentDirURL = rootNode?.url ?? StorageManager.shared.storageDirectoryURL
        }

        let newFileItem = NSMenuItem(title: "New File...", action: #selector(contextNewFile(_:)), keyEquivalent: "")
        newFileItem.target = self
        newFileItem.representedObject = parentDirURL
        menu.addItem(newFileItem)

        let newFolderItem = NSMenuItem(title: "New Folder...", action: #selector(contextNewFolder(_:)), keyEquivalent: "")
        newFolderItem.target = self
        newFolderItem.representedObject = parentDirURL
        menu.addItem(newFolderItem)

        menu.addItem(NSMenuItem.separator())

        if let node = node {
            let revealItem = NSMenuItem(title: "Reveal in Finder", action: #selector(contextRevealInFinder(_:)), keyEquivalent: "")
            revealItem.target = self
            revealItem.representedObject = node.url
            menu.addItem(revealItem)

            let renameItem = NSMenuItem(title: "Rename...", action: #selector(contextRename(_:)), keyEquivalent: "")
            renameItem.target = self
            renameItem.representedObject = node.url
            menu.addItem(renameItem)

            let deleteItem = NSMenuItem(title: "Move to Trash", action: #selector(contextDelete(_:)), keyEquivalent: "")
            deleteItem.target = self
            deleteItem.representedObject = node.url
            menu.addItem(deleteItem)
        }

        return menu
    }

    @objc private func contextNewFile(_ sender: NSMenuItem) {
        guard let targetDir = sender.representedObject as? URL else { return }

        let alert = NSAlert()
        alert.messageText = "New File"
        alert.informativeText = "Enter file name (e.g. document.txt):"
        alert.addButton(withTitle: "Create")
        alert.addButton(withTitle: "Cancel")

        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 220, height: 24))
        input.stringValue = "Untitled.txt"
        alert.accessoryView = input

        guard let window = self.window else { return }
        alert.beginSheetModal(for: window) { [weak self] response in
            guard response == .alertFirstButtonReturn else { return }
            let name = input.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { return }

            let newFileURL = targetDir.appendingPathComponent(name)
            if !FileManager.default.fileExists(atPath: newFileURL.path) {
                try? "".write(to: newFileURL, atomically: true, encoding: .utf8)
            }
            self?.reload()
            self?.selectFile(url: newFileURL)
            self?.onOpenFile?(newFileURL)
        }
    }

    @objc private func contextNewFolder(_ sender: NSMenuItem) {
        guard let targetDir = sender.representedObject as? URL else { return }

        let alert = NSAlert()
        alert.messageText = "New Folder"
        alert.informativeText = "Enter folder name:"
        alert.addButton(withTitle: "Create")
        alert.addButton(withTitle: "Cancel")

        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 220, height: 24))
        input.stringValue = "New Folder"
        alert.accessoryView = input

        guard let window = self.window else { return }
        alert.beginSheetModal(for: window) { [weak self] response in
            guard response == .alertFirstButtonReturn else { return }
            let name = input.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { return }

            let newFolderURL = targetDir.appendingPathComponent(name)
            try? FileManager.default.createDirectory(at: newFolderURL, withIntermediateDirectories: true)
            let parentRel = self?.relativePath(for: targetDir) ?? ""
            if !parentRel.isEmpty {
                self?.expandedFolderPaths.insert(parentRel)
                self?.saveExpansionState()
            }
            self?.reload()
        }
    }

    @objc private func contextRevealInFinder(_ sender: NSMenuItem) {
        guard let url = sender.representedObject as? URL else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    @objc private func contextRename(_ sender: NSMenuItem) {
        guard let oldURL = sender.representedObject as? URL else { return }

        let alert = NSAlert()
        alert.messageText = "Rename"
        alert.informativeText = "Enter new name for '\(oldURL.lastPathComponent)':"
        alert.addButton(withTitle: "Rename")
        alert.addButton(withTitle: "Cancel")

        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 220, height: 24))
        input.stringValue = oldURL.lastPathComponent
        alert.accessoryView = input

        guard let window = self.window else { return }
        alert.beginSheetModal(for: window) { [weak self] response in
            guard response == .alertFirstButtonReturn else { return }
            let newName = input.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !newName.isEmpty, newName != oldURL.lastPathComponent else { return }

            let newURL = oldURL.deletingLastPathComponent().appendingPathComponent(newName)
            do {
                try FileManager.default.moveItem(at: oldURL, to: newURL)
                if let oldRel = self?.relativePath(for: oldURL),
                   let newRel = self?.relativePath(for: newURL) {
                    var updated = Set<String>()
                    for p in self?.expandedFolderPaths ?? [] {
                        if p == oldRel {
                            updated.insert(newRel)
                        } else if p.hasPrefix(oldRel + "/") {
                            let sub = String(p.dropFirst(oldRel.count))
                            updated.insert(newRel + sub)
                        } else {
                            updated.insert(p)
                        }
                    }
                    self?.expandedFolderPaths = updated
                    self?.saveExpansionState()
                }
                self?.reload()
                self?.selectFile(url: newURL)
                self?.onFileRenamed?(oldURL, newURL)
            } catch {
                let errAlert = NSAlert()
                errAlert.messageText = "Failed to rename"
                errAlert.informativeText = error.localizedDescription
                errAlert.runModal()
            }
        }
    }

    @objc private func contextDelete(_ sender: NSMenuItem) {
        guard let url = sender.representedObject as? URL else { return }

        let alert = NSAlert()
        alert.messageText = "Move to Trash"
        alert.informativeText = "Are you sure you want to move '\(url.lastPathComponent)' to Trash?"
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Trash")
        alert.addButton(withTitle: "Cancel")

        guard let window = self.window else { return }
        alert.beginSheetModal(for: window) { [weak self] response in
            guard response == .alertFirstButtonReturn else { return }
            do {
                try FileManager.default.trashItem(at: url, resultingItemURL: nil)
                if let delRel = self?.relativePath(for: url) {
                    self?.expandedFolderPaths = (self?.expandedFolderPaths ?? []).filter { p in
                        p != delRel && !p.hasPrefix(delRel + "/")
                    }
                    self?.saveExpansionState()
                }
                self?.reload()
                self?.onFileDeleted?(url)
            } catch {
                let errAlert = NSAlert()
                errAlert.messageText = "Failed to delete"
                errAlert.informativeText = error.localizedDescription
                errAlert.runModal()
            }
        }
    }
}

