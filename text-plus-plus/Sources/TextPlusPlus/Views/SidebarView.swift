import AppKit

final class SidebarView: NSView {
    var onOpenFile: ((URL) -> Void)?
    var onNewDocument: (() -> Void)?
    var onChangeStorageFolder: (() -> Void)?
    var onFileDeleted: ((URL) -> Void)?
    var onFileRenamed: ((URL, URL) -> Void)?
    var onFileDropped: (([URL]) -> Void)?

    private let headerView = NSView()
    private let headerLabel = NSTextField(labelWithString: "WORKSPACE")
    private let settingsButton = NSButton()
    private let newFileButton = NSButton()
    private let refreshButton = NSButton()

    public let fileTreeView = FileTreeView()

    private let footerView = NSView()
    private let folderIconView = NSImageView()
    private let folderNameLabel = NSTextField(labelWithString: "saved_files")
    private let changeFolderButton = NSButton()

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupViews()
        updateStorageLabel()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        updateStorageLabel()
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

        // 1. Header
        headerView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(headerView)

        headerLabel.font = NSFont.systemFont(ofSize: 11, weight: .bold)
        headerLabel.textColor = .secondaryLabelColor
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(headerLabel)

        settingsButton.title = "⚙"
        settingsButton.isBordered = false
        settingsButton.font = NSFont.systemFont(ofSize: 13, weight: .regular)
        settingsButton.contentTintColor = .secondaryLabelColor
        settingsButton.toolTip = "Settings (Cmd+,)"
        settingsButton.target = self
        settingsButton.action = #selector(settingsClicked)
        settingsButton.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(settingsButton)

        refreshButton.title = "↻"
        refreshButton.isBordered = false
        refreshButton.font = NSFont.systemFont(ofSize: 14, weight: .regular)
        refreshButton.contentTintColor = .secondaryLabelColor
        refreshButton.toolTip = "Refresh file tree"
        refreshButton.target = self
        refreshButton.action = #selector(refreshClicked)
        refreshButton.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(refreshButton)

        newFileButton.title = "+"
        newFileButton.isBordered = false
        newFileButton.font = NSFont.systemFont(ofSize: 15, weight: .semibold)
        newFileButton.contentTintColor = .secondaryLabelColor
        newFileButton.toolTip = "New file in workspace"
        newFileButton.target = self
        newFileButton.action = #selector(newFileClicked)
        newFileButton.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(newFileButton)

        // 2. Middle File Tree View
        fileTreeView.translatesAutoresizingMaskIntoConstraints = false
        fileTreeView.onOpenFile = { [weak self] url in
            self?.onOpenFile?(url)
        }
        fileTreeView.onFileDeleted = { [weak self] url in
            self?.onFileDeleted?(url)
        }
        fileTreeView.onFileRenamed = { [weak self] oldURL, newURL in
            self?.onFileRenamed?(oldURL, newURL)
        }
        addSubview(fileTreeView)

        // 3. Footer
        footerView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(footerView)

        if #available(macOS 11.0, *), let img = NSImage(systemSymbolName: "folder", accessibilityDescription: nil) {
            folderIconView.image = img
            folderIconView.contentTintColor = .secondaryLabelColor
        }
        folderIconView.translatesAutoresizingMaskIntoConstraints = false
        footerView.addSubview(folderIconView)

        folderNameLabel.font = NSFont.systemFont(ofSize: 11, weight: .regular)
        folderNameLabel.textColor = .secondaryLabelColor
        folderNameLabel.lineBreakMode = .byTruncatingMiddle
        folderNameLabel.translatesAutoresizingMaskIntoConstraints = false
        footerView.addSubview(folderNameLabel)

        changeFolderButton.title = "Change..."
        changeFolderButton.isBordered = false
        changeFolderButton.font = NSFont.systemFont(ofSize: 11, weight: .regular)
        changeFolderButton.contentTintColor = .linkColor
        changeFolderButton.target = self
        changeFolderButton.action = #selector(changeFolderClicked)
        changeFolderButton.translatesAutoresizingMaskIntoConstraints = false
        footerView.addSubview(changeFolderButton)

        NSLayoutConstraint.activate([
            // Header
            headerView.topAnchor.constraint(equalTo: topAnchor),
            headerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 34),

            headerLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 12),
            headerLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),

            settingsButton.trailingAnchor.constraint(equalTo: refreshButton.leadingAnchor, constant: -4),
            settingsButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            settingsButton.widthAnchor.constraint(equalToConstant: 22),
            settingsButton.heightAnchor.constraint(equalToConstant: 22),

            refreshButton.trailingAnchor.constraint(equalTo: newFileButton.leadingAnchor, constant: -4),
            refreshButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            refreshButton.widthAnchor.constraint(equalToConstant: 22),
            refreshButton.heightAnchor.constraint(equalToConstant: 22),

            newFileButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -8),
            newFileButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            newFileButton.widthAnchor.constraint(equalToConstant: 22),
            newFileButton.heightAnchor.constraint(equalToConstant: 22),

            // Middle Tree
            fileTreeView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            fileTreeView.leadingAnchor.constraint(equalTo: leadingAnchor),
            fileTreeView.trailingAnchor.constraint(equalTo: trailingAnchor),
            fileTreeView.bottomAnchor.constraint(equalTo: footerView.topAnchor),

            // Footer
            footerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            footerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            footerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            footerView.heightAnchor.constraint(equalToConstant: 32),

            folderIconView.leadingAnchor.constraint(equalTo: footerView.leadingAnchor, constant: 10),
            folderIconView.centerYAnchor.constraint(equalTo: footerView.centerYAnchor),
            folderIconView.widthAnchor.constraint(equalToConstant: 14),
            folderIconView.heightAnchor.constraint(equalToConstant: 14),

            folderNameLabel.leadingAnchor.constraint(equalTo: folderIconView.trailingAnchor, constant: 6),
            folderNameLabel.centerYAnchor.constraint(equalTo: footerView.centerYAnchor),

            changeFolderButton.leadingAnchor.constraint(equalTo: folderNameLabel.trailingAnchor, constant: 4),
            changeFolderButton.trailingAnchor.constraint(equalTo: footerView.trailingAnchor, constant: -8),
            changeFolderButton.centerYAnchor.constraint(equalTo: footerView.centerYAnchor)
        ])
    }

    @objc private func handleThemeDidChange(_ notification: Notification) {
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let drawRect = bounds.intersection(dirtyRect)
        if drawRect.isEmpty { return }

        let theme = StorageManager.shared.appTheme
        theme.panelBackground.setFill()
        drawRect.fill()

        // Top separator above footer
        let footerSepRect = NSRect(x: 0, y: 32, width: bounds.width, height: 1)
        theme.separatorLine.setFill()
        footerSepRect.fill()

        // Bottom separator below header
        let headerSepRect = NSRect(x: 0, y: bounds.height - 34, width: bounds.width, height: 1)
        headerSepRect.fill()
    }

    func setRootDirectory(url: URL) {
        fileTreeView.setRootDirectory(url: url)
        updateStorageLabel()
    }

    func reloadTree() {
        fileTreeView.reload()
    }

    func selectFile(url: URL?, revealParent: Bool = false) {
        fileTreeView.selectFile(url: url, revealParent: revealParent)
    }

    func updateStorageLabel() {
        let url = StorageManager.shared.storageDirectoryURL
        folderNameLabel.stringValue = url.lastPathComponent
        folderNameLabel.toolTip = url.path
    }

    @objc private func newFileClicked() {
        onNewDocument?()
    }

    @objc private func settingsClicked() {
        SettingsWindowController.shared.presentSettings()
    }

    @objc private func refreshClicked() {
        fileTreeView.reload()
    }

    @objc private func changeFolderClicked() {
        onChangeStorageFolder?()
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
