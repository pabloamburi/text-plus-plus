import AppKit

@objc protocol EditorActions: AnyObject {
    func openDocument(_ sender: Any?)
    func saveDocument(_ sender: Any?)
    func saveDocumentAs(_ sender: Any?)
    func exportJSONTableToExcel(_ sender: Any?)
    func renameDocument(_ sender: Any?)
    func changeStorageDirectory(_ sender: Any?)
    func newTab(_ sender: Any?)
    func closeTab(_ sender: Any?)
    func nextTab(_ sender: Any?)
    func previousTab(_ sender: Any?)
    func toggleSidebar(_ sender: Any?)
    func toggleLineNumbers(_ sender: Any?)
    func toggleWordWrap(_ sender: Any?)
    func toggleJSONTableView(_ sender: Any?)
    func zoomIn(_ sender: Any?)
    func zoomOut(_ sender: Any?)
    func resetZoom(_ sender: Any?)
    func jumpToLine(_ sender: Any?)
}

final class MainMenu {
    static func setup() {
        let mainMenu = NSMenu()

        // 1. Application Menu (Text++)
        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenuItem.submenu = appMenu

        appMenu.addItem(withTitle: "About Text++", action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        appMenu.addItem(NSMenuItem.separator())

        let settingsItem = NSMenuItem(title: "Settings...", action: #selector(AppDelegate.openSettings(_:)), keyEquivalent: ",")
        settingsItem.target = AppDelegate.shared
        appMenu.addItem(settingsItem)

        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: "Hide Text++", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")

        let hideOthers = NSMenuItem(title: "Hide Others", action: #selector(NSApplication.hideOtherApplications(_:)), keyEquivalent: "h")
        hideOthers.keyEquivalentModifierMask = [.command, .option]
        appMenu.addItem(hideOthers)

        appMenu.addItem(withTitle: "Show All", action: #selector(NSApplication.unhideAllApplications(_:)), keyEquivalent: "")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: "Quit Text++", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        mainMenu.addItem(appMenuItem)

        // 2. File Menu
        let fileMenuItem = NSMenuItem()
        let fileMenu = NSMenu(title: "File")
        fileMenuItem.submenu = fileMenu

        let newTabItem = NSMenuItem(title: "New Tab", action: #selector(EditorActions.newTab(_:)), keyEquivalent: "t")
        fileMenu.addItem(newTabItem)

        let newWindowItem = NSMenuItem(title: "New Window", action: #selector(AppDelegate.newDocument(_:)), keyEquivalent: "n")
        newWindowItem.target = AppDelegate.shared
        fileMenu.addItem(newWindowItem)

        let openItem = NSMenuItem(title: "Open...", action: #selector(EditorActions.openDocument(_:)), keyEquivalent: "o")
        fileMenu.addItem(openItem)

        let changeDirItem = NSMenuItem(title: "Change Storage Folder...", action: #selector(EditorActions.changeStorageDirectory(_:)), keyEquivalent: "")
        fileMenu.addItem(changeDirItem)

        fileMenu.addItem(NSMenuItem.separator())

        let saveItem = NSMenuItem(title: "Save", action: #selector(EditorActions.saveDocument(_:)), keyEquivalent: "s")
        fileMenu.addItem(saveItem)

        let saveAsItem = NSMenuItem(title: "Save As...", action: #selector(EditorActions.saveDocumentAs(_:)), keyEquivalent: "S")
        saveAsItem.keyEquivalentModifierMask = [.command, .shift]
        fileMenu.addItem(saveAsItem)

        let exportExcelItem = NSMenuItem(title: "Export JSON Table to Excel (.xlsx)...", action: #selector(EditorActions.exportJSONTableToExcel(_:)), keyEquivalent: "E")
        exportExcelItem.keyEquivalentModifierMask = [.command, .shift]
        fileMenu.addItem(exportExcelItem)

        let renameItem = NSMenuItem(title: "Rename...", action: #selector(EditorActions.renameDocument(_:)), keyEquivalent: "R")
        renameItem.keyEquivalentModifierMask = [.command, .shift]
        fileMenu.addItem(renameItem)

        fileMenu.addItem(NSMenuItem.separator())

        let closeTabItem = NSMenuItem(title: "Close Tab", action: #selector(EditorActions.closeTab(_:)), keyEquivalent: "w")
        fileMenu.addItem(closeTabItem)

        let closeWindowItem = NSMenuItem(title: "Close Window", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "W")
        closeWindowItem.keyEquivalentModifierMask = [.command, .shift]
        fileMenu.addItem(closeWindowItem)

        mainMenu.addItem(fileMenuItem)

        // 3. Edit Menu
        let editMenuItem = NSMenuItem()
        let editMenu = NSMenu(title: "Edit")
        editMenuItem.submenu = editMenu

        editMenu.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        let redoItem = NSMenuItem(title: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        redoItem.keyEquivalentModifierMask = [.command, .shift]
        editMenu.addItem(redoItem)

        editMenu.addItem(NSMenuItem.separator())
        editMenu.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")

        editMenu.addItem(NSMenuItem.separator())

        // Find Submenu
        let findMenuItem = NSMenuItem(title: "Find", action: nil, keyEquivalent: "")
        let findMenu = NSMenu(title: "Find")
        findMenuItem.submenu = findMenu

        let findItem = NSMenuItem(title: "Find...", action: #selector(NSTextView.performFindPanelAction(_:)), keyEquivalent: "f")
        findItem.tag = NSTextFinder.Action.showFindInterface.rawValue
        findMenu.addItem(findItem)

        let nextItem = NSMenuItem(title: "Find Next", action: #selector(NSTextView.performFindPanelAction(_:)), keyEquivalent: "g")
        nextItem.tag = NSTextFinder.Action.nextMatch.rawValue
        findMenu.addItem(nextItem)

        let prevItem = NSMenuItem(title: "Find Previous", action: #selector(NSTextView.performFindPanelAction(_:)), keyEquivalent: "G")
        prevItem.keyEquivalentModifierMask = [.command, .shift]
        prevItem.tag = NSTextFinder.Action.previousMatch.rawValue
        findMenu.addItem(prevItem)

        let useSelectionItem = NSMenuItem(title: "Use Selection for Find", action: #selector(NSTextView.performFindPanelAction(_:)), keyEquivalent: "e")
        useSelectionItem.tag = NSTextFinder.Action.setSearchString.rawValue
        findMenu.addItem(useSelectionItem)

        editMenu.addItem(findMenuItem)

        let gotoItem = NSMenuItem(title: "Go to Line...", action: #selector(EditorActions.jumpToLine(_:)), keyEquivalent: "j")
        editMenu.addItem(gotoItem)

        mainMenu.addItem(editMenuItem)

        // 4. View Menu
        let viewMenuItem = NSMenuItem()
        let viewMenu = NSMenu(title: "View")
        viewMenuItem.submenu = viewMenu

        let toggleSidebarItem = NSMenuItem(title: "Toggle Sidebar", action: #selector(EditorActions.toggleSidebar(_:)), keyEquivalent: "b")
        viewMenu.addItem(toggleSidebarItem)

        let nextTabItem = NSMenuItem(title: "Next Tab", action: #selector(EditorActions.nextTab(_:)), keyEquivalent: "}")
        nextTabItem.keyEquivalentModifierMask = [.command, .shift]
        viewMenu.addItem(nextTabItem)

        let prevTabItem = NSMenuItem(title: "Previous Tab", action: #selector(EditorActions.previousTab(_:)), keyEquivalent: "{")
        prevTabItem.keyEquivalentModifierMask = [.command, .shift]
        viewMenu.addItem(prevTabItem)

        viewMenu.addItem(NSMenuItem.separator())

        viewMenu.addItem(withTitle: "Zoom In", action: #selector(EditorActions.zoomIn(_:)), keyEquivalent: "+")
        viewMenu.addItem(withTitle: "Zoom Out", action: #selector(EditorActions.zoomOut(_:)), keyEquivalent: "-")
        viewMenu.addItem(withTitle: "Actual Size", action: #selector(EditorActions.resetZoom(_:)), keyEquivalent: "0")
        viewMenu.addItem(NSMenuItem.separator())

        let toggleLinesItem = NSMenuItem(title: "Toggle Line Numbers", action: #selector(EditorActions.toggleLineNumbers(_:)), keyEquivalent: "L")
        toggleLinesItem.keyEquivalentModifierMask = [.command, .shift]
        viewMenu.addItem(toggleLinesItem)

        let toggleWrapItem = NSMenuItem(title: "Toggle Word Wrap", action: #selector(EditorActions.toggleWordWrap(_:)), keyEquivalent: "w")
        toggleWrapItem.keyEquivalentModifierMask = [.command, .option]
        viewMenu.addItem(toggleWrapItem)

        let toggleJSONTableItem = NSMenuItem(title: "Toggle JSON Table View", action: #selector(EditorActions.toggleJSONTableView(_:)), keyEquivalent: "j")
        toggleJSONTableItem.keyEquivalentModifierMask = [.command, .option]
        viewMenu.addItem(toggleJSONTableItem)

        viewMenu.addItem(NSMenuItem.separator())

        // Typography Submenu (Global Font Setting)
        let fontMenuItem = NSMenuItem(title: "Typography", action: nil, keyEquivalent: "")
        let fontMenu = NSMenu(title: "Typography")
        fontMenuItem.submenu = fontMenu

        let defaultFontItem = NSMenuItem(title: EditorFontStyle.defaultFont.displayName, action: #selector(AppDelegate.selectDefaultFont(_:)), keyEquivalent: "")
        defaultFontItem.target = AppDelegate.shared
        fontMenu.addItem(defaultFontItem)

        let monoFontItem = NSMenuItem(title: EditorFontStyle.monospace.displayName, action: #selector(AppDelegate.selectMonospaceFont(_:)), keyEquivalent: "")
        monoFontItem.target = AppDelegate.shared
        fontMenu.addItem(monoFontItem)

        viewMenu.addItem(fontMenuItem)

        // Theme Submenu (Global Color Palette Setting)
        let themeMenuItem = NSMenuItem(title: "Theme", action: nil, keyEquivalent: "")
        let themeMenu = NSMenu(title: "Theme")
        themeMenuItem.submenu = themeMenu

        for (idx, theme) in AppTheme.allCases.enumerated() {
            let item = NSMenuItem(title: theme.displayName, action: #selector(AppDelegate.selectThemeFromMenu(_:)), keyEquivalent: "")
            item.tag = idx
            item.target = AppDelegate.shared
            themeMenu.addItem(item)
        }

        themeMenu.addItem(NSMenuItem.separator())

        let alwaysWhiteItem = NSMenuItem(title: "Keep Document Content Always White", action: #selector(AppDelegate.toggleAlwaysWhiteDocument(_:)), keyEquivalent: "")
        alwaysWhiteItem.target = AppDelegate.shared
        themeMenu.addItem(alwaysWhiteItem)

        viewMenu.addItem(themeMenuItem)

        mainMenu.addItem(viewMenuItem)

        // 5. Window Menu
        let windowMenuItem = NSMenuItem()
        let windowMenu = NSMenu(title: "Window")
        windowMenuItem.submenu = windowMenu

        windowMenu.addItem(withTitle: "Minimize", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        windowMenu.addItem(withTitle: "Zoom", action: #selector(NSWindow.performZoom(_:)), keyEquivalent: "")
        windowMenu.addItem(NSMenuItem.separator())
        windowMenu.addItem(withTitle: "Bring All to Front", action: #selector(NSApplication.arrangeInFront(_:)), keyEquivalent: "")

        NSApplication.shared.windowsMenu = windowMenu
        mainMenu.addItem(windowMenuItem)

        NSApplication.shared.mainMenu = mainMenu
    }
}
