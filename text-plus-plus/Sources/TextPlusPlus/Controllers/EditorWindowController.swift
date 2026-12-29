import AppKit
import UniformTypeIdentifiers

final class EditorWindowController: NSWindowController, NSWindowDelegate, NSTextViewDelegate, NSSplitViewDelegate, NSMenuItemValidation {
    private var splitView: NSSplitView!
    private var sidebarView: SidebarView!
    private var tabBarView: TabBarView!
    private var editorContainerView: NSView!
    private var scrollView: NSScrollView!
    private var textView: EditorTextView!
    private var jsonTableView: JSONTableView!
    private var lineNumberRuler: LineNumberRulerView!
    private var statusBar: StatusBarView!

    private(set) var documents: [DocumentItem] = []
    private(set) var currentIndex: Int = 0
    private var untitledCounter: Int = 1

    private var isWordWrapEnabled: Bool = true
    private var isSidebarVisible: Bool = true
    private var lastSidebarWidth: CGFloat = 200

    var currentDocument: DocumentItem? {
        guard currentIndex >= 0 && currentIndex < documents.count else { return nil }
        return documents[currentIndex]
    }

    init(fileURL: URL? = nil) {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 950, height: 620),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        super.init(window: window)

        setupWindow()
        setupUI()

        let storageURL = StorageManager.shared.storageDirectoryURL
        sidebarView.setRootDirectory(url: storageURL)

        if let fileURL = fileURL {
            openFile(from: fileURL)
        } else {
            restoreOrLoadInitialDocuments(from: storageURL)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupWindow() {
        guard let window = window else { return }
        window.delegate = self
        window.center()
        window.minSize = NSSize(width: 550, height: 350)
        window.titleVisibility = .visible
        window.titlebarAppearsTransparent = false
        window.isReleasedWhenClosed = false
        window.backgroundColor = StorageManager.shared.appTheme.editorBackground

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleThemeDidChange(_:)),
            name: .appThemeDidChange,
            object: nil
        )
    }

    @objc private func handleThemeDidChange(_ notification: Notification) {
        let storage = StorageManager.shared
        window?.backgroundColor = storage.appTheme.panelBackground
        scrollView?.backgroundColor = storage.effectiveEditorBackground
        sidebarView?.fileTreeView.innerOutlineView.reloadData()
    }

    private func setupUI() {
        guard let window = window, let initialContentView = window.contentView else { return }

        // Wrap window contentView in DragDropContainerView
        let dropContentView = DragDropContainerView(frame: initialContentView.bounds)
        window.contentView = dropContentView
        let contentView = dropContentView
        dropContentView.onFileDropped = { [weak self] urls in
            self?.handleDroppedURLs(urls)
        }

        // Main horizontal NSSplitView
        splitView = NSSplitView(frame: contentView.bounds)
        splitView.translatesAutoresizingMaskIntoConstraints = false
        splitView.isVertical = true
        splitView.dividerStyle = .thin
        splitView.delegate = self
        contentView.addSubview(splitView)

        NSLayoutConstraint.activate([
            splitView.topAnchor.constraint(equalTo: contentView.topAnchor),
            splitView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            splitView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            splitView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])

        // 1. Left Sidebar
        sidebarView = SidebarView(frame: NSRect(x: 0, y: 0, width: 200, height: contentView.bounds.height))
        sidebarView.translatesAutoresizingMaskIntoConstraints = false
        splitView.addSubview(sidebarView)

        sidebarView.onOpenFile = { [weak self] url in
            self?.openFile(from: url)
        }
        sidebarView.onNewDocument = { [weak self] in
            self?.addNewDocument()
        }
        sidebarView.onChangeStorageFolder = { [weak self] in
            self?.changeStorageDirectory(nil)
        }
        sidebarView.onFileDeleted = { [weak self] url in
            self?.handleFileDeleted(at: url)
        }
        sidebarView.onFileRenamed = { [weak self] oldURL, newURL in
            self?.handleFileRenamed(from: oldURL, to: newURL)
        }
        sidebarView.onFileDropped = { [weak self] urls in
            self?.handleDroppedURLs(urls)
        }

        // 2. Right Editor Container (Drag & Drop enabled)
        let container = DragDropContainerView(frame: NSRect(x: 200, y: 0, width: contentView.bounds.width - 200, height: contentView.bounds.height))
        container.translatesAutoresizingMaskIntoConstraints = false
        container.onFileDropped = { [weak self] urls in
            self?.handleDroppedURLs(urls)
        }
        editorContainerView = container
        splitView.addSubview(editorContainerView)

        // 2b. ScrollView + EditorTextView (Center)
        scrollView = NSScrollView(frame: .zero)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.backgroundColor = StorageManager.shared.effectiveEditorBackground
        editorContainerView.addSubview(scrollView)

        // 2b-bis. JSONTableView (Hidden by default, shown when JSON Table mode is active)
        jsonTableView = JSONTableView(frame: .zero)
        jsonTableView.translatesAutoresizingMaskIntoConstraints = false
        jsonTableView.isHidden = true
        jsonTableView.onRequestTextView = { [weak self] in
            self?.setJSONTableViewActive(false)
        }
        jsonTableView.onExportExcel = { [weak self] in
            self?.exportJSONTableToExcel(nil)
        }
        editorContainerView.addSubview(jsonTableView)

        // 2c. StatusBar (Bottom)
        statusBar = StatusBarView(frame: .zero)
        statusBar.translatesAutoresizingMaskIntoConstraints = false
        editorContainerView.addSubview(statusBar)

        // 2a. TabBarView (Top of editor container - added LAST to be above scrollView)
        tabBarView = TabBarView(frame: .zero)
        tabBarView.translatesAutoresizingMaskIntoConstraints = false
        editorContainerView.addSubview(tabBarView)

        tabBarView.onSelectTab = { [weak self] index in
            self?.switchToDocument(at: index)
        }
        tabBarView.onCloseTab = { [weak self] index in
            self?.closeDocument(at: index)
        }
        tabBarView.onRenameTab = { [weak self] index in
            self?.promptRenameDocument(at: index)
        }
        tabBarView.onCloseOtherTabs = { [weak self] index in
            self?.closeOtherDocuments(except: index)
        }
        tabBarView.onMoveTab = { [weak self] fromIndex, toIndex in
            self?.moveDocument(from: fromIndex, to: toIndex)
        }
        tabBarView.onNewTab = { [weak self] in
            self?.addNewDocument()
        }
        tabBarView.onToggleJSONTable = { [weak self] in
            self?.toggleJSONTableView(nil)
        }
        tabBarView.onFileDropped = { [weak self] urls in
            self?.handleDroppedURLs(urls)
        }

        NSLayoutConstraint.activate([
            // TabBar constraints
            tabBarView.topAnchor.constraint(equalTo: editorContainerView.topAnchor),
            tabBarView.leadingAnchor.constraint(equalTo: editorContainerView.leadingAnchor),
            tabBarView.trailingAnchor.constraint(equalTo: editorContainerView.trailingAnchor),
            tabBarView.heightAnchor.constraint(equalToConstant: 34),

            // ScrollView constraints
            scrollView.topAnchor.constraint(equalTo: tabBarView.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: editorContainerView.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: editorContainerView.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: statusBar.topAnchor),

            // JSONTableView constraints (same area as ScrollView)
            jsonTableView.topAnchor.constraint(equalTo: tabBarView.bottomAnchor),
            jsonTableView.leadingAnchor.constraint(equalTo: editorContainerView.leadingAnchor),
            jsonTableView.trailingAnchor.constraint(equalTo: editorContainerView.trailingAnchor),
            jsonTableView.bottomAnchor.constraint(equalTo: statusBar.topAnchor),

            // StatusBar constraints
            statusBar.leadingAnchor.constraint(equalTo: editorContainerView.leadingAnchor),
            statusBar.trailingAnchor.constraint(equalTo: editorContainerView.trailingAnchor),
            statusBar.bottomAnchor.constraint(equalTo: editorContainerView.bottomAnchor),
            statusBar.heightAnchor.constraint(equalToConstant: 24)
        ])

        contentView.layoutSubtreeIfNeeded()
        splitView.setPosition(200, ofDividerAt: 0)

        // TextKit stack
        let contentSize = scrollView.contentSize
        let textStorage = NSTextStorage()
        let layoutManager = NSLayoutManager()
        textStorage.addLayoutManager(layoutManager)

        let textContainer = NSTextContainer(containerSize: NSSize(width: max(100, contentSize.width), height: CGFloat.greatestFiniteMagnitude))
        textContainer.widthTracksTextView = true
        layoutManager.addTextContainer(textContainer)

        let initialFrame = NSRect(origin: .zero, size: NSSize(width: max(100, contentSize.width), height: max(100, contentSize.height)))
        textView = EditorTextView(frame: initialFrame, textContainer: textContainer)
        textView.minSize = NSSize(width: 0.0, height: contentSize.height)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.isEditable = true
        textView.isSelectable = true
        textView.delegate = self

        scrollView.documentView = textView

        // Line Number Ruler
        lineNumberRuler = LineNumberRulerView(textView: textView)
        scrollView.verticalRulerView = lineNumberRuler
        scrollView.hasVerticalRuler = true
        scrollView.rulersVisible = true

        textView.onStatsChanged = { [weak self] stats in
            self?.statusBar.update(with: stats)
        }
        textView.onFileDropped = { [weak self] urls in
            self?.handleDroppedURLs(urls)
        }
    }

    // MARK: - Drag & Drop File Handling
    func handleDroppedURLs(_ urls: [URL]) {
        for url in urls {
            var isDir: ObjCBool = false
            if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue {
                StorageManager.shared.storageDirectoryURL = url
                sidebarView.setRootDirectory(url: url)
                sidebarView.updateStorageLabel()
            } else {
                openFile(from: url)
            }
        }
    }

    override func showWindow(_ sender: Any?) {
        super.showWindow(sender)
        window?.makeFirstResponder(textView)
    }

    // MARK: - Document & Tab Management
    func addNewDocument() {
        let doc = DocumentItem(untitledNumber: untitledCounter)
        untitledCounter += 1
        documents.append(doc)
        switchToDocument(at: documents.count - 1)
        saveCurrentSession()
    }

    private func restoreOrLoadInitialDocuments(from storageURL: URL) {
        if let session = StorageManager.shared.loadSession(), !session.openDocuments.isEmpty {
            for item in session.openDocuments {
                let url = URL(fileURLWithPath: item.path)
                if FileManager.default.fileExists(atPath: url.path) {
                    if let data = try? Data(contentsOf: url),
                       let content = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii) {
                        let doc = DocumentItem(fileURL: url, content: content)
                        doc.cursorRange = NSRange(location: item.cursorLocation, length: item.cursorLength)
                        documents.append(doc)
                    }
                }
            }

            if !documents.isEmpty {
                let targetIndex = min(session.activeIndex, documents.count - 1)
                switchToDocument(at: max(0, targetIndex))
                return
            }
        }

        loadFallbackDocuments(from: storageURL)
    }

    private func loadFallbackDocuments(from storageURL: URL) {
        let fm = FileManager.default
        let keys: [URLResourceKey] = [.isRegularFileKey]
        var textFiles: [URL] = []

        if let enumerator = fm.enumerator(at: storageURL, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles, .skipsPackageDescendants]) {
            for case let fileURL as URL in enumerator {
                var isDir: ObjCBool = false
                if fm.fileExists(atPath: fileURL.path, isDirectory: &isDir), !isDir.boolValue {
                    let ext = fileURL.pathExtension.lowercased()
                    if ["txt", "md", "markdown", "swift", "py", "js", "ts", "json", "html", "css", "sh", "yaml", "yml", "csv", "log", ""].contains(ext) {
                        textFiles.append(fileURL)
                        if textFiles.count >= 10 {
                            break
                        }
                    }
                }
            }
        }

        textFiles.sort { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }

        if textFiles.isEmpty {
            addNewDocument()
        } else {
            for fileURL in textFiles {
                if let data = try? Data(contentsOf: fileURL),
                   let content = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii) {
                    let doc = DocumentItem(fileURL: fileURL, content: content)
                    documents.append(doc)
                }
            }
            if !documents.isEmpty {
                switchToDocument(at: 0)
            } else {
                addNewDocument()
            }
        }
    }

    func openFile(from url: URL, updateSession: Bool = true) {
        // If already open, switch to it
        if let existingIndex = documents.firstIndex(where: { $0.fileURL?.standardizedFileURL == url.standardizedFileURL }) {
            switchToDocument(at: existingIndex)
            return
        }

        do {
            let data = try Data(contentsOf: url)
            guard let content = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii) else {
                showErrorAlert(message: "Cannot open file", informative: "File encoding not supported (expected UTF-8).")
                return
            }

            let doc = DocumentItem(fileURL: url, content: content)

            // If the only current document is a clean Untitled-1 with empty text, replace it
            if documents.count == 1 && documents[0].fileURL == nil && !documents[0].isDirty && documents[0].text.isEmpty {
                documents[0] = doc
                switchToDocument(at: 0)
            } else {
                documents.append(doc)
                switchToDocument(at: documents.count - 1)
            }

            if updateSession {
                saveCurrentSession()
            }
        } catch {
            showErrorAlert(message: "Failed to open file", informative: error.localizedDescription)
        }
    }

    func handleFileDeleted(at deletedURL: URL) {
        if let idx = documents.firstIndex(where: { $0.fileURL == deletedURL }) {
            documents.remove(at: idx)
            if documents.isEmpty {
                addNewDocument()
            } else {
                let newIndex = min(idx, documents.count - 1)
                switchToDocument(at: newIndex)
            }
        }
    }

    func handleFileRenamed(from oldURL: URL, to newURL: URL) {
        if let doc = documents.first(where: { $0.fileURL == oldURL }) {
            doc.fileURL = newURL
            doc.title = newURL.lastPathComponent
            updateViewsState()
        }
    }

    func switchToDocument(at index: Int) {
        guard index >= 0 && index < documents.count else { return }

        // Sync current document state before leaving
        if currentIndex >= 0 && currentIndex < documents.count && currentIndex != index {
            let prevDoc = documents[currentIndex]
            prevDoc.text = textView.string
            prevDoc.cursorRange = textView.selectedRange()
        }

        currentIndex = index
        let doc = documents[index]

        textView.currentLanguage = doc.language
        textView.string = doc.text
        textView.applyFont()
        textView.layoutManager?.ensureLayout(for: textView.textContainer!)
        lineNumberRuler.invalidateLineNumbers()
        textView.setSelectedRange(doc.cursorRange)
        textView.scrollRangeToVisible(doc.cursorRange)
        textView.recalculateStats()

        applyDocumentViewMode(for: doc)
        updateViewsState()
        saveCurrentSession()
    }

    func moveDocument(from fromIndex: Int, to toIndex: Int) {
        guard fromIndex >= 0 && fromIndex < documents.count,
              toIndex >= 0 && toIndex < documents.count,
              fromIndex != toIndex else {
            return
        }

        let activeDoc = currentDocument
        let movedDoc = documents.remove(at: fromIndex)
        documents.insert(movedDoc, at: toIndex)

        if let active = activeDoc, let newActiveIndex = documents.firstIndex(of: active) {
            currentIndex = newActiveIndex
        }

        updateViewsState()
        saveCurrentSession()
    }

    func closeDocument(at index: Int) {
        guard index >= 0 && index < documents.count else { return }
        let doc = documents[index]

        // Auto-save upon close if dirty or new
        if doc.isDirty || doc.fileURL == nil {
            StorageManager.shared.saveDocument(doc)
        }

        documents.remove(at: index)
        sidebarView.reloadTree()

        if documents.isEmpty {
            addNewDocument()
        } else {
            let newIndex = min(index, documents.count - 1)
            switchToDocument(at: newIndex)
        }
        saveCurrentSession()
    }

    private func updateViewsState() {
        guard let doc = currentDocument else { return }

        window?.title = doc.title
        window?.representedURL = doc.fileURL
        window?.isDocumentEdited = doc.isDirty

        tabBarView.updateTabs(documents: documents, selectedIndex: currentIndex)
        tabBarView.updateJSONToggle(isVisible: doc.isJSONCapable, isTableActive: doc.isTableViewActive)
        sidebarView.selectFile(url: doc.fileURL)
        statusBar.updateLanguage(doc.isJSONCapable ? .json : doc.language)
    }

    private func applyDocumentViewMode(for doc: DocumentItem) {
        if doc.isTableViewActive && doc.isJSONCapable {
            jsonTableView.currentFontSize = max(10, textView.currentFontSize - 1)
            jsonTableView.loadJSON(text: doc.text, rootTitle: doc.title)
            scrollView.isHidden = true
            jsonTableView.isHidden = false
        } else {
            doc.isTableViewActive = false
            jsonTableView.isHidden = true
            scrollView.isHidden = false
        }
    }

    func setJSONTableViewActive(_ active: Bool) {
        guard let doc = currentDocument else { return }
        if active && !doc.isJSONCapable { return }

        if active {
            doc.text = textView.string
            doc.cursorRange = textView.selectedRange()
        }

        doc.isTableViewActive = active
        applyDocumentViewMode(for: doc)
        updateViewsState()

        if !active {
            window?.makeFirstResponder(textView)
        }
    }

    @objc func toggleJSONTableView(_ sender: Any?) {
        guard let doc = currentDocument else { return }
        if !doc.isJSONCapable { return }
        setJSONTableViewActive(!doc.isTableViewActive)
    }

    @objc func exportJSONTableToExcel(_ sender: Any?) {
        guard let doc = currentDocument, doc.isJSONCapable else { return }

        let exportTitle: String
        let exportColumns: [String]
        let exportRows: [JSONTableRow]

        if doc.isTableViewActive, let snapshot = jsonTableView.currentExportSnapshot() {
            exportTitle = snapshot.title
            exportColumns = snapshot.columns
            exportRows = snapshot.rows
        } else {
            doc.text = textView.string
            switch JSONTableData.parse(jsonString: doc.text) {
            case .success(let tableData):
                exportTitle = doc.title
                exportColumns = tableData.columns
                exportRows = tableData.rows
            case .failure(let error):
                showErrorAlert(message: "Cannot export JSON", informative: error.localizedDescription)
                return
            }
        }

        guard !exportColumns.isEmpty else {
            showErrorAlert(message: "Nothing to export", informative: "The current JSON table has no columns to export.")
            return
        }

        let baseName = (doc.title as NSString).deletingPathExtension
        let cleanLevel = exportTitle
            .replacingOccurrences(of: doc.title, with: "")
            .replacingOccurrences(of: "›", with: "-")
            .replacingOccurrences(of: "#", with: "row")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: CharacterSet(charactersIn: "-_."))
        let suggestedName = cleanLevel.isEmpty ? "\(baseName).xlsx" : "\(baseName)-\(cleanLevel).xlsx"

        let panel = NSSavePanel()
        panel.title = "Export JSON Table to Excel"
        panel.nameFieldStringValue = suggestedName
        panel.directoryURL = doc.fileURL?.deletingLastPathComponent() ?? StorageManager.shared.storageDirectoryURL
        if let xlsxType = UTType(filenameExtension: "xlsx") {
            panel.allowedContentTypes = [xlsxType]
        }

        guard let window = self.window else { return }
        panel.beginSheetModal(for: window) { [weak self] response in
            guard response == .OK, var url = panel.url else { return }
            if url.pathExtension.lowercased() != "xlsx" {
                url = url.appendingPathExtension("xlsx")
            }
            do {
                try ExcelExporter.exportToXLSX(
                    columns: exportColumns,
                    rows: exportRows,
                    sheetName: exportTitle,
                    to: url
                )
                NSWorkspace.shared.activateFileViewerSelecting([url])
            } catch {
                self?.showErrorAlert(message: "Excel Export Failed", informative: error.localizedDescription)
            }
        }
    }

    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        if menuItem.action == #selector(exportJSONTableToExcel(_:)) ||
           menuItem.action == #selector(toggleJSONTableView(_:)) {
            return currentDocument?.isJSONCapable ?? false
        }
        return true
    }

    // MARK: - NSTextViewDelegate
    func textDidChange(_ notification: Notification) {
        guard let doc = currentDocument else { return }
        doc.text = textView.string
        if !doc.isDirty {
            doc.isDirty = true
            window?.isDocumentEdited = true
            tabBarView.updateTabs(documents: documents, selectedIndex: currentIndex)
        }
        tabBarView.updateJSONToggle(isVisible: doc.isJSONCapable, isTableActive: doc.isTableViewActive)
        statusBar.updateLanguage(doc.isJSONCapable ? .json : doc.language)
    }

    // MARK: - Actions
    @objc func newTab(_ sender: Any?) {
        addNewDocument()
    }

    @objc func closeTab(_ sender: Any?) {
        closeDocument(at: currentIndex)
    }

    @objc func renameDocument(_ sender: Any?) {
        promptRenameDocument(at: currentIndex)
    }

    func promptRenameDocument(at index: Int) {
        guard index >= 0 && index < documents.count else { return }
        let doc = documents[index]

        if currentIndex != index {
            switchToDocument(at: index)
        }

        let alert = NSAlert()
        alert.messageText = "Rename File"
        alert.informativeText = "Enter new name for '\(doc.title)':"
        alert.addButton(withTitle: "Rename")
        alert.addButton(withTitle: "Cancel")

        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        input.stringValue = doc.title
        alert.accessoryView = input

        guard let window = self.window else { return }
        alert.beginSheetModal(for: window) { [weak self] response in
            guard response == .alertFirstButtonReturn, let self = self else { return }
            let newName = input.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !newName.isEmpty, newName != doc.title else { return }

            if newName.contains("/") || newName.contains(":") {
                self.showErrorAlert(message: "Invalid file name", informative: "A file name cannot contain '/' or ':'.")
                return
            }

            self.performRenameDocument(at: index, to: newName)
        }

        window.makeFirstResponder(input)
        if let editor = input.currentEditor(), let dotIdx = doc.title.lastIndex(of: ".") {
            let baseLen = doc.title.distance(from: doc.title.startIndex, to: dotIdx)
            editor.selectedRange = NSRange(location: 0, length: baseLen)
        }
    }

    private func performRenameDocument(at index: Int, to newName: String) {
        guard index >= 0 && index < documents.count else { return }
        let doc = documents[index]

        if let oldURL = doc.fileURL {
            let parentDir = oldURL.deletingLastPathComponent()
            let newURL = parentDir.appendingPathComponent(newName)

            if newURL.path == oldURL.path { return }

            if FileManager.default.fileExists(atPath: newURL.path) {
                showErrorAlert(message: "File already exists", informative: "A file named '\(newName)' already exists in this folder.")
                return
            }

            do {
                if doc.isDirty {
                    doc.text = textView.string
                    try doc.text.write(to: oldURL, atomically: true, encoding: .utf8)
                }
                try FileManager.default.moveItem(at: oldURL, to: newURL)
                doc.fileURL = newURL
                doc.title = newName
                doc.isDirty = false

                if currentIndex == index {
                    textView.currentLanguage = doc.language
                }
                updateViewsState()
                sidebarView.reloadTree()
                sidebarView.selectFile(url: newURL)
                saveCurrentSession()
            } catch {
                showErrorAlert(message: "Failed to rename file", informative: error.localizedDescription)
            }
        } else {
            let storageDir = StorageManager.shared.storageDirectoryURL
            let targetURL = storageDir.appendingPathComponent(newName)

            if FileManager.default.fileExists(atPath: targetURL.path) {
                showErrorAlert(message: "File already exists", informative: "A file named '\(newName)' already exists in the workspace folder.")
                return
            }

            doc.title = newName
            doc.fileURL = targetURL
            doc.text = textView.string
            StorageManager.shared.saveDocument(doc)

            if currentIndex == index {
                textView.currentLanguage = doc.language
            }
            updateViewsState()
            sidebarView.reloadTree()
            sidebarView.selectFile(url: targetURL)
            saveCurrentSession()
        }
    }

    func closeOtherDocuments(except keepIndex: Int) {
        guard keepIndex >= 0 && keepIndex < documents.count else { return }
        let docToKeep = documents[keepIndex]

        for (i, doc) in documents.enumerated() where i != keepIndex {
            if doc.isDirty || doc.fileURL == nil {
                StorageManager.shared.saveDocument(doc)
            }
        }

        documents = [docToKeep]
        currentIndex = 0
        updateViewsState()
        sidebarView.reloadTree()
        saveCurrentSession()
    }

    @objc func nextTab(_ sender: Any?) {
        if documents.count > 1 {
            let next = (currentIndex + 1) % documents.count
            switchToDocument(at: next)
        }
    }

    @objc func previousTab(_ sender: Any?) {
        if documents.count > 1 {
            let prev = (currentIndex - 1 + documents.count) % documents.count
            switchToDocument(at: prev)
        }
    }

    @objc func toggleSidebar(_ sender: Any?) {
        isSidebarVisible.toggle()
        if isSidebarVisible {
            splitView.setPosition(lastSidebarWidth > 50 ? lastSidebarWidth : 200, ofDividerAt: 0)
        } else {
            lastSidebarWidth = sidebarView.frame.width
            splitView.setPosition(0, ofDividerAt: 0)
        }
    }

    @objc func openDocument(_ sender: Any?) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        panel.allowedContentTypes = [.text, .plainText, .sourceCode]

        guard let window = window else { return }
        panel.beginSheetModal(for: window) { [weak self] response in
            guard response == .OK else { return }
            for url in panel.urls {
                self?.openFile(from: url)
            }
        }
    }

    @objc func saveDocument(_ sender: Any?) {
        guard let doc = currentDocument else { return }
        doc.text = textView.string

        if doc.fileURL == nil {
            saveDocumentAs(sender)
        } else {
            StorageManager.shared.saveDocument(doc)
            sidebarView.reloadTree()
            updateViewsState()
        }
    }

    @objc func saveDocumentAs(_ sender: Any?) {
        guard let doc = currentDocument else { return }
        doc.text = textView.string

        let panel = NSSavePanel()
        panel.title = "Save Document"
        panel.nameFieldStringValue = doc.title
        panel.directoryURL = doc.fileURL?.deletingLastPathComponent() ?? StorageManager.shared.storageDirectoryURL

        guard let window = window else { return }
        panel.beginSheetModal(for: window) { [weak self] response in
            guard response == .OK, let url = panel.url else { return }
            doc.fileURL = url
            StorageManager.shared.saveDocument(doc)
            self?.sidebarView.reloadTree()
            self?.updateViewsState()
        }
    }

    @objc func changeStorageDirectory(_ sender: Any?) {
        guard let window = window else { return }
        StorageManager.shared.chooseCustomDirectory(window: window) { [weak self] newURL in
            self?.refreshStorageDirectory(newURL)
        }
    }

    func refreshStorageDirectory(_ url: URL) {
        sidebarView.setRootDirectory(url: url)
        sidebarView.updateStorageLabel()
    }

    @objc func toggleLineNumbers(_ sender: Any?) {
        scrollView.rulersVisible.toggle()
    }

    @objc func toggleWordWrap(_ sender: Any?) {
        isWordWrapEnabled.toggle()
        guard let textContainer = textView.textContainer else { return }

        let contentWidth = scrollView.contentSize.width

        if isWordWrapEnabled {
            scrollView.hasHorizontalScroller = false
            textView.isHorizontallyResizable = false
            textView.isVerticallyResizable = true
            textView.autoresizingMask = [.width]
            textContainer.widthTracksTextView = true
            textContainer.containerSize = NSSize(width: contentWidth, height: CGFloat.greatestFiniteMagnitude)
        } else {
            scrollView.hasHorizontalScroller = true
            textView.isHorizontallyResizable = true
            textView.isVerticallyResizable = true
            textView.autoresizingMask = []
            textContainer.widthTracksTextView = false
            textContainer.containerSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        }
        textView.applyFont()
        textView.layoutManager?.ensureLayout(for: textContainer)
        lineNumberRuler.invalidateLineNumbers()
    }

    @objc func zoomIn(_ sender: Any?) {
        if textView.currentFontSize < 48 {
            textView.currentFontSize += 1
            jsonTableView.currentFontSize = max(10, textView.currentFontSize - 1)
            lineNumberRuler.invalidateLineNumbers()
        }
    }

    @objc func zoomOut(_ sender: Any?) {
        if textView.currentFontSize > 9 {
            textView.currentFontSize -= 1
            jsonTableView.currentFontSize = max(10, textView.currentFontSize - 1)
            lineNumberRuler.invalidateLineNumbers()
        }
    }

    @objc func resetZoom(_ sender: Any?) {
        textView.currentFontSize = 13
        jsonTableView.currentFontSize = 12
        lineNumberRuler.invalidateLineNumbers()
    }

    @objc func jumpToLine(_ sender: Any?) {
        let alert = NSAlert()
        alert.messageText = "Go to Line"
        alert.informativeText = "Enter line number (1 to \(lineNumberRuler.totalLinesCount)):"
        alert.alertStyle = .informational
        alert.addButton(withTitle: "Go")
        alert.addButton(withTitle: "Cancel")

        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 180, height: 24))
        input.placeholderString = "Line number"
        alert.accessoryView = input

        guard let window = window else { return }
        alert.beginSheetModal(for: window) { [weak self] response in
            guard response == .alertFirstButtonReturn,
                  let self = self,
                  let targetLine = Int(input.stringValue),
                  targetLine >= 1 else { return }

            self.scrollAndSelect(lineNumber: targetLine)
        }
    }

    private func scrollAndSelect(lineNumber: Int) {
        let nsString = textView.string as NSString
        let length = nsString.length

        var currentLine = 1
        var index = 0

        while index < length && currentLine < lineNumber {
            let ch = nsString.character(at: index)
            if ch == 0x0A {
                currentLine += 1
            }
            index += 1
        }

        let targetRange = NSRange(location: min(index, length), length: 0)
        textView.setSelectedRange(targetRange)
        textView.scrollRangeToVisible(targetRange)
    }

    private func showErrorAlert(message: String, informative: String) {
        let alert = NSAlert()
        alert.messageText = message
        alert.informativeText = informative
        alert.alertStyle = .warning
        if let window = window {
            alert.beginSheetModal(for: window)
        } else {
            alert.runModal()
        }
    }

    // MARK: - Auto-Save on Window / App Close
    func autoSaveAllDocuments() {
        // Sync currently edited text into currentDocument
        if let doc = currentDocument {
            doc.text = textView.string
            doc.cursorRange = textView.selectedRange()
        }
        StorageManager.shared.autoSaveAll(documents: documents)
        saveCurrentSession()
    }

    func saveCurrentSession() {
        if let doc = currentDocument {
            doc.text = textView.string
            doc.cursorRange = textView.selectedRange()
        }
        StorageManager.shared.saveSession(documents: documents, activeIndex: currentIndex)
    }

    // MARK: - NSSplitViewDelegate
    func splitView(_ splitView: NSSplitView, constrainMinCoordinate proposedMinimumPosition: CGFloat, ofSubviewAt dividerIndex: Int) -> CGFloat {
        return 140
    }

    func splitView(_ splitView: NSSplitView, constrainMaxCoordinate proposedMaximumPosition: CGFloat, ofSubviewAt dividerIndex: Int) -> CGFloat {
        return 380
    }

    func splitView(_ splitView: NSSplitView, canCollapseSubview subview: NSView) -> Bool {
        return subview === sidebarView
    }

    // MARK: - NSWindowDelegate
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        autoSaveAllDocuments()
        return true
    }

    func windowWillClose(_ notification: Notification) {
        autoSaveAllDocuments()
        AppDelegate.shared.windowWillClose(self)
    }
}
