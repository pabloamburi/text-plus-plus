import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuItemValidation {
    static private(set) var shared: AppDelegate!

    private var windowControllers: [EditorWindowController] = []

    override init() {
        super.init()
        AppDelegate.shared = self
        StorageManager.shared.onStorageDirectoryChanged = { [weak self] newURL in
            guard let self = self else { return }
            for controller in self.windowControllers {
                controller.refreshStorageDirectory(newURL)
            }
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        StorageManager.shared.applyAppearance()
        MainMenu.setup()

        let cliArgs = Array(CommandLine.arguments.dropFirst())
        var openedAny = false

        for arg in cliArgs {
            if !arg.starts(with: "-") {
                let url = URL(fileURLWithPath: arg)
                createWindow(with: url)
                openedAny = true
            }
        }

        // Only create an empty/session window if no window was already created
        if !openedAny && windowControllers.isEmpty {
            createWindow(with: nil)
        }

        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationWillTerminate(_ notification: Notification) {
        for controller in windowControllers {
            controller.autoSaveAllDocuments()
        }
    }

    // MARK: - Opening Files from macOS ("Open With...", Finder, Dock, CLI)
    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            openFileURL(url)
        }
    }

    func application(_ sender: NSApplication, openFiles filenames: [String]) {
        for filename in filenames {
            let url = URL(fileURLWithPath: filename)
            openFileURL(url)
        }
    }

    func application(_ sender: NSApplication, openFile filename: String) -> Bool {
        let url = URL(fileURLWithPath: filename)
        openFileURL(url)
        return true
    }

    private func openFileURL(_ url: URL) {
        if let keyController = windowControllers.first(where: { $0.window?.isKeyWindow == true }) ?? windowControllers.first {
            keyController.openFile(from: url)
            keyController.window?.makeKeyAndOrderFront(self)
        } else {
            createWindow(with: url)
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            createWindow(with: nil)
        }
        return true
    }

    @objc func newDocument(_ sender: Any?) {
        createWindow(with: nil)
    }

    func createWindow(with url: URL? = nil) {
        let controller = EditorWindowController(fileURL: url)
        windowControllers.append(controller)
        controller.showWindow(self)
        controller.window?.makeKeyAndOrderFront(self)
    }

    func windowWillClose(_ controller: EditorWindowController) {
        windowControllers.removeAll { $0 === controller }
    }

    // MARK: - Global Settings & Font Selection
    @objc func openSettings(_ sender: Any?) {
        SettingsWindowController.shared.presentSettings()
    }

    @objc func selectDefaultFont(_ sender: Any?) {
        StorageManager.shared.editorFontStyle = .defaultFont
    }

    @objc func selectMonospaceFont(_ sender: Any?) {
        StorageManager.shared.editorFontStyle = .monospace
    }

    @objc func selectThemeFromMenu(_ sender: NSMenuItem) {
        let cases = AppTheme.allCases
        guard sender.tag >= 0 && sender.tag < cases.count else { return }
        StorageManager.shared.appTheme = cases[sender.tag]
    }

    @objc func toggleAlwaysWhiteDocument(_ sender: Any?) {
        StorageManager.shared.alwaysWhiteDocumentBackground.toggle()
    }

    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        if menuItem.action == #selector(selectDefaultFont(_:)) {
            menuItem.state = (StorageManager.shared.editorFontStyle == .defaultFont) ? .on : .off
            return true
        }
        if menuItem.action == #selector(selectMonospaceFont(_:)) {
            menuItem.state = (StorageManager.shared.editorFontStyle == .monospace) ? .on : .off
            return true
        }
        if menuItem.action == #selector(selectThemeFromMenu(_:)) {
            let cases = AppTheme.allCases
            if menuItem.tag >= 0 && menuItem.tag < cases.count {
                menuItem.state = (StorageManager.shared.appTheme == cases[menuItem.tag]) ? .on : .off
            }
            return true
        }
        if menuItem.action == #selector(toggleAlwaysWhiteDocument(_:)) {
            menuItem.state = StorageManager.shared.alwaysWhiteDocumentBackground ? .on : .off
            return true
        }
        return true
    }
}
