import AppKit

final class SettingsWindowController: NSWindowController {
    static let shared = SettingsWindowController()

    private let themePopUp = NSPopUpButton(frame: .zero, pullsDown: false)
    private let alwaysWhiteCheck = NSButton(checkboxWithTitle: "Keep document content always white", target: nil, action: nil)
    private let fontPopUp = NSPopUpButton(frame: .zero, pullsDown: false)
    private let previewBox = NSBox()
    private let previewField = NSTextField(labelWithString: "")
    private let storagePathLabel = NSTextField(labelWithString: "")

    private init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 450, height: 320),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "Settings"
        window.isReleasedWhenClosed = false
        window.center()

        super.init(window: window)
        setupUI()
        refreshState()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(settingsDidChangeExternally(_:)),
            name: .editorFontStyleDidChange,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(settingsDidChangeExternally(_:)),
            name: .appThemeDidChange,
            object: nil
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupUI() {
        guard let contentView = window?.contentView else { return }

        // 1. Appearance & Typography Section Title
        let appearanceHeader = NSTextField(labelWithString: "Appearance & Typography")
        appearanceHeader.font = NSFont.systemFont(ofSize: 13, weight: .semibold)
        appearanceHeader.textColor = .labelColor
        appearanceHeader.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(appearanceHeader)

        // Theme row
        let themeLabel = NSTextField(labelWithString: "Color Theme:")
        themeLabel.font = NSFont.systemFont(ofSize: 12, weight: .regular)
        themeLabel.textColor = .secondaryLabelColor
        themeLabel.alignment = .right
        themeLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(themeLabel)

        themePopUp.translatesAutoresizingMaskIntoConstraints = false
        for theme in AppTheme.allCases {
            themePopUp.addItem(withTitle: theme.displayName)
        }
        themePopUp.target = self
        themePopUp.action = #selector(themeSelectionChanged(_:))
        contentView.addSubview(themePopUp)

        // Always white document background checkbox
        alwaysWhiteCheck.font = NSFont.systemFont(ofSize: 12, weight: .regular)
        alwaysWhiteCheck.target = self
        alwaysWhiteCheck.action = #selector(alwaysWhiteToggled(_:))
        alwaysWhiteCheck.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(alwaysWhiteCheck)

        // Font row
        let fontLabel = NSTextField(labelWithString: "Editor Font:")
        fontLabel.font = NSFont.systemFont(ofSize: 12, weight: .regular)
        fontLabel.textColor = .secondaryLabelColor
        fontLabel.alignment = .right
        fontLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(fontLabel)

        fontPopUp.translatesAutoresizingMaskIntoConstraints = false
        for style in EditorFontStyle.allCases {
            fontPopUp.addItem(withTitle: style.displayName)
        }
        fontPopUp.target = self
        fontPopUp.action = #selector(fontSelectionChanged(_:))
        contentView.addSubview(fontPopUp)

        let fontHint = NSTextField(labelWithString: "Global settings applied to all notes and documents.")
        fontHint.font = NSFont.systemFont(ofSize: 11, weight: .regular)
        fontHint.textColor = .tertiaryLabelColor
        fontHint.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(fontHint)

        // Live alignment & theme preview box
        previewBox.boxType = .custom
        previewBox.cornerRadius = 6
        previewBox.borderWidth = 1
        previewBox.borderColor = .separatorColor
        previewBox.fillColor = .textBackgroundColor
        previewBox.contentViewMargins = NSSize(width: 10, height: 8)
        previewBox.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(previewBox)

        previewField.stringValue = "Item A       120.00   [OK]\nItem Largo    45.50   [OK]"
        previewField.maximumNumberOfLines = 2
        previewField.textColor = .textColor
        previewField.translatesAutoresizingMaskIntoConstraints = false
        previewBox.contentView?.addSubview(previewField)

        if let boxContent = previewBox.contentView {
            NSLayoutConstraint.activate([
                previewField.topAnchor.constraint(equalTo: boxContent.topAnchor),
                previewField.leadingAnchor.constraint(equalTo: boxContent.leadingAnchor),
                previewField.trailingAnchor.constraint(equalTo: boxContent.trailingAnchor),
                previewField.bottomAnchor.constraint(equalTo: boxContent.bottomAnchor)
            ])
        }

        // Divider
        let divider = NSBox()
        divider.boxType = .separator
        divider.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(divider)

        // 2. Storage Section
        let storageHeader = NSTextField(labelWithString: "Workspace Storage")
        storageHeader.font = NSFont.systemFont(ofSize: 13, weight: .semibold)
        storageHeader.textColor = .labelColor
        storageHeader.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(storageHeader)

        storagePathLabel.font = NSFont.systemFont(ofSize: 11, weight: .regular)
        storagePathLabel.textColor = .secondaryLabelColor
        storagePathLabel.lineBreakMode = .byTruncatingMiddle
        storagePathLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(storagePathLabel)

        let changeFolderButton = NSButton(title: "Change...", target: self, action: #selector(changeStorageFolder(_:)))
        changeFolderButton.bezelStyle = .rounded
        changeFolderButton.controlSize = .small
        changeFolderButton.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(changeFolderButton)

        NSLayoutConstraint.activate([
            appearanceHeader.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            appearanceHeader.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),

            themeLabel.topAnchor.constraint(equalTo: appearanceHeader.bottomAnchor, constant: 14),
            themeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            themeLabel.widthAnchor.constraint(equalToConstant: 85),

            themePopUp.centerYAnchor.constraint(equalTo: themeLabel.centerYAnchor),
            themePopUp.leadingAnchor.constraint(equalTo: themeLabel.trailingAnchor, constant: 10),
            themePopUp.widthAnchor.constraint(equalToConstant: 230),

            alwaysWhiteCheck.topAnchor.constraint(equalTo: themePopUp.bottomAnchor, constant: 10),
            alwaysWhiteCheck.leadingAnchor.constraint(equalTo: themePopUp.leadingAnchor),

            fontLabel.topAnchor.constraint(equalTo: alwaysWhiteCheck.bottomAnchor, constant: 12),
            fontLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            fontLabel.widthAnchor.constraint(equalToConstant: 85),

            fontPopUp.centerYAnchor.constraint(equalTo: fontLabel.centerYAnchor),
            fontPopUp.leadingAnchor.constraint(equalTo: fontLabel.trailingAnchor, constant: 10),
            fontPopUp.widthAnchor.constraint(equalToConstant: 230),

            fontHint.topAnchor.constraint(equalTo: fontPopUp.bottomAnchor, constant: 8),
            fontHint.leadingAnchor.constraint(equalTo: fontPopUp.leadingAnchor),

            previewBox.topAnchor.constraint(equalTo: fontHint.bottomAnchor, constant: 10),
            previewBox.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            previewBox.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),

            divider.topAnchor.constraint(equalTo: previewBox.bottomAnchor, constant: 16),
            divider.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            divider.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),

            storageHeader.topAnchor.constraint(equalTo: divider.bottomAnchor, constant: 14),
            storageHeader.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),

            storagePathLabel.topAnchor.constraint(equalTo: storageHeader.bottomAnchor, constant: 8),
            storagePathLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            storagePathLabel.trailingAnchor.constraint(lessThanOrEqualTo: changeFolderButton.leadingAnchor, constant: -10),

            changeFolderButton.centerYAnchor.constraint(equalTo: storagePathLabel.centerYAnchor),
            changeFolderButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24)
        ])
    }

    func refreshState() {
        let storage = StorageManager.shared
        let currentTheme = storage.appTheme
        if let themeIdx = AppTheme.allCases.firstIndex(of: currentTheme) {
            themePopUp.selectItem(at: themeIdx)
        }

        alwaysWhiteCheck.state = storage.alwaysWhiteDocumentBackground ? .on : .off

        let currentStyle = storage.editorFontStyle
        if let fontIdx = EditorFontStyle.allCases.firstIndex(of: currentStyle) {
            fontPopUp.selectItem(at: fontIdx)
        }

        previewBox.fillColor = storage.effectiveEditorBackground
        previewBox.borderColor = currentTheme.separatorLine
        previewField.textColor = storage.effectiveEditorText
        previewField.font = currentStyle.font(ofSize: 12)
        storagePathLabel.stringValue = storage.storageDirectoryURL.path
    }

    @objc private func themeSelectionChanged(_ sender: NSPopUpButton) {
        let idx = sender.indexOfSelectedItem
        let cases = AppTheme.allCases
        guard idx >= 0 && idx < cases.count else { return }
        StorageManager.shared.appTheme = cases[idx]
        refreshState()
    }

    @objc private func alwaysWhiteToggled(_ sender: NSButton) {
        StorageManager.shared.alwaysWhiteDocumentBackground = (sender.state == .on)
        refreshState()
    }

    @objc private func fontSelectionChanged(_ sender: NSPopUpButton) {
        let idx = sender.indexOfSelectedItem
        let cases = EditorFontStyle.allCases
        guard idx >= 0 && idx < cases.count else { return }
        StorageManager.shared.editorFontStyle = cases[idx]
        refreshState()
    }

    @objc private func settingsDidChangeExternally(_ notification: Notification) {
        refreshState()
    }

    @objc private func changeStorageFolder(_ sender: Any?) {
        guard let window = self.window else { return }
        StorageManager.shared.chooseCustomDirectory(window: window) { [weak self] url in
            self?.storagePathLabel.stringValue = url.path
        }
    }

    func presentSettings() {
        refreshState()
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
