import AppKit

public enum EditorFontStyle: String, CaseIterable, Codable {
    case defaultFont = "default"
    case monospace = "monospace"

    public var displayName: String {
        switch self {
        case .defaultFont:
            return "Default (SF)"
        case .monospace:
            return "Monospace (Menlo)"
        }
    }

    public func font(ofSize size: CGFloat) -> NSFont {
        switch self {
        case .defaultFont:
            return NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
        case .monospace:
            return NSFont(name: "Menlo-Regular", size: size)
                ?? NSFont.userFixedPitchFont(ofSize: size)
                ?? NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
        }
    }
}

public enum AppTheme: String, CaseIterable, Codable {
    case dark = "dark"
    case light = "light"
    case gray = "gray"
    case softGreen = "softGreen"
    case softBlue = "softBlue"

    public var displayName: String {
        switch self {
        case .dark:
            return "Dark (Oscuro)"
        case .light:
            return "Light (Blanco)"
        case .gray:
            return "Gray (Gris)"
        case .softGreen:
            return "Soft Green (Verde Clarito)"
        case .softBlue:
            return "Soft Blue (Celeste Clarito)"
        }
    }

    public var appearance: NSAppearance? {
        switch self {
        case .dark:
            return NSAppearance(named: .darkAqua)
        case .light, .gray, .softGreen, .softBlue:
            return NSAppearance(named: .aqua)
        }
    }

    public var editorBackground: NSColor {
        switch self {
        case .dark:
            return NSColor(calibratedRed: 0.11, green: 0.12, blue: 0.16, alpha: 1.0) // #1C1F29 Deep Slate
        case .light:
            return NSColor(calibratedRed: 1.00, green: 1.00, blue: 1.00, alpha: 1.0) // #FFFFFF Pure White
        case .gray:
            return NSColor(calibratedRed: 0.92, green: 0.93, blue: 0.94, alpha: 1.0) // #EAECEF Soft Gray
        case .softGreen:
            return NSColor(calibratedRed: 0.92, green: 0.96, blue: 0.93, alpha: 1.0) // #EAF6EE Soft Mint Green
        case .softBlue:
            return NSColor(calibratedRed: 0.92, green: 0.96, blue: 0.99, alpha: 1.0) // #EAF4FC Soft Sky Blue
        }
    }

    public var editorText: NSColor {
        switch self {
        case .dark:
            return NSColor(calibratedRed: 0.94, green: 0.95, blue: 0.97, alpha: 1.0) // #F0F3F8 Crisp Light
        case .light:
            return NSColor(calibratedRed: 0.11, green: 0.13, blue: 0.17, alpha: 1.0) // #1C212B Deep Ink
        case .gray:
            return NSColor(calibratedRed: 0.12, green: 0.13, blue: 0.16, alpha: 1.0) // #1E2229 Charcoal Ink
        case .softGreen:
            return NSColor(calibratedRed: 0.09, green: 0.17, blue: 0.13, alpha: 1.0) // #162B20 Forest Ink
        case .softBlue:
            return NSColor(calibratedRed: 0.08, green: 0.15, blue: 0.21, alpha: 1.0) // #152536 Navy Ink
        }
    }

    public var cursorColor: NSColor {
        switch self {
        case .dark:
            return NSColor(calibratedRed: 0.35, green: 0.78, blue: 0.98, alpha: 1.0) // #59C7FA Apple Cyan
        case .light:
            return NSColor(calibratedRed: 0.00, green: 0.48, blue: 1.00, alpha: 1.0) // #007AFF Apple Blue
        case .gray:
            return NSColor(calibratedRed: 0.23, green: 0.36, blue: 0.86, alpha: 1.0) // #3B5BDB Slate Blue
        case .softGreen:
            return NSColor(calibratedRed: 0.09, green: 0.54, blue: 0.34, alpha: 1.0) // #168A56 Emerald
        case .softBlue:
            return NSColor(calibratedRed: 0.04, green: 0.45, blue: 0.85, alpha: 1.0) // #0B72D9 Ocean Blue
        }
    }

    public var selectedTextBackground: NSColor {
        switch self {
        case .dark:
            return NSColor(calibratedRed: 0.18, green: 0.33, blue: 0.50, alpha: 1.0)
        case .light:
            return NSColor(calibratedRed: 0.72, green: 0.85, blue: 1.00, alpha: 1.0)
        case .gray:
            return NSColor(calibratedRed: 0.77, green: 0.82, blue: 0.91, alpha: 1.0)
        case .softGreen:
            return NSColor(calibratedRed: 0.74, green: 0.90, blue: 0.80, alpha: 1.0)
        case .softBlue:
            return NSColor(calibratedRed: 0.72, green: 0.86, blue: 0.98, alpha: 1.0)
        }
    }

    public var panelBackground: NSColor {
        switch self {
        case .dark:
            return NSColor(calibratedRed: 0.09, green: 0.10, blue: 0.13, alpha: 1.0) // #171921
        case .light:
            return NSColor(calibratedRed: 0.95, green: 0.96, blue: 0.97, alpha: 1.0) // #F2F4F7
        case .gray:
            return NSColor(calibratedRed: 0.86, green: 0.87, blue: 0.90, alpha: 1.0) // #DCDFE5
        case .softGreen:
            return NSColor(calibratedRed: 0.85, green: 0.93, blue: 0.88, alpha: 1.0) // #D9EDE0
        case .softBlue:
            return NSColor(calibratedRed: 0.85, green: 0.92, blue: 0.97, alpha: 1.0) // #D8EAF8
        }
    }

    public var rulerBackground: NSColor {
        switch self {
        case .dark:
            return NSColor(calibratedRed: 0.10, green: 0.11, blue: 0.15, alpha: 1.0) // #191C26
        case .light:
            return NSColor(calibratedRed: 0.97, green: 0.97, blue: 0.98, alpha: 1.0) // #F7F8FA
        case .gray:
            return NSColor(calibratedRed: 0.89, green: 0.90, blue: 0.93, alpha: 1.0) // #E3E6EC
        case .softGreen:
            return NSColor(calibratedRed: 0.88, green: 0.95, blue: 0.91, alpha: 1.0) // #E1F2E7
        case .softBlue:
            return NSColor(calibratedRed: 0.88, green: 0.94, blue: 0.98, alpha: 1.0) // #E1F0FB
        }
    }

    public var rulerText: NSColor {
        switch self {
        case .dark:
            return NSColor(calibratedRed: 0.42, green: 0.46, blue: 0.55, alpha: 1.0)
        case .light:
            return NSColor(calibratedRed: 0.56, green: 0.59, blue: 0.65, alpha: 1.0)
        case .gray:
            return NSColor(calibratedRed: 0.43, green: 0.46, blue: 0.51, alpha: 1.0)
        case .softGreen:
            return NSColor(calibratedRed: 0.37, green: 0.52, blue: 0.44, alpha: 1.0)
        case .softBlue:
            return NSColor(calibratedRed: 0.36, green: 0.48, blue: 0.59, alpha: 1.0)
        }
    }

    public var rulerActiveText: NSColor {
        switch self {
        case .dark:
            return NSColor(calibratedRed: 0.35, green: 0.78, blue: 0.98, alpha: 1.0) // #59C7FA
        case .light:
            return NSColor(calibratedRed: 0.00, green: 0.48, blue: 1.00, alpha: 1.0) // #007AFF
        case .gray:
            return NSColor(calibratedRed: 0.17, green: 0.27, blue: 0.72, alpha: 1.0)
        case .softGreen:
            return NSColor(calibratedRed: 0.07, green: 0.47, blue: 0.29, alpha: 1.0)
        case .softBlue:
            return NSColor(calibratedRed: 0.03, green: 0.38, blue: 0.73, alpha: 1.0)
        }
    }

    public var activeTabBackground: NSColor {
        switch self {
        case .dark:
            return NSColor(calibratedRed: 0.16, green: 0.18, blue: 0.24, alpha: 1.0) // #292E3D
        case .light:
            return NSColor(calibratedRed: 1.00, green: 1.00, blue: 1.00, alpha: 1.0) // #FFFFFF
        case .gray:
            return NSColor(calibratedRed: 0.95, green: 0.96, blue: 0.97, alpha: 1.0)
        case .softGreen:
            return NSColor(calibratedRed: 0.95, green: 0.99, blue: 0.96, alpha: 1.0)
        case .softBlue:
            return NSColor(calibratedRed: 0.95, green: 0.98, blue: 1.00, alpha: 1.0)
        }
    }

    public var inactiveTabBackground: NSColor {
        switch self {
        case .dark:
            return NSColor(calibratedRed: 0.09, green: 0.10, blue: 0.13, alpha: 1.0)
        case .light:
            return NSColor(calibratedRed: 0.91, green: 0.92, blue: 0.94, alpha: 1.0)
        case .gray:
            return NSColor(calibratedRed: 0.82, green: 0.84, blue: 0.87, alpha: 1.0)
        case .softGreen:
            return NSColor(calibratedRed: 0.80, green: 0.89, blue: 0.83, alpha: 1.0)
        case .softBlue:
            return NSColor(calibratedRed: 0.78, green: 0.88, blue: 0.96, alpha: 1.0)
        }
    }

    public var separatorLine: NSColor {
        switch self {
        case .dark:
            return NSColor(calibratedWhite: 1.0, alpha: 0.09)
        case .light:
            return NSColor(calibratedWhite: 0.0, alpha: 0.11)
        case .gray:
            return NSColor(calibratedWhite: 0.0, alpha: 0.14)
        case .softGreen:
            return NSColor(calibratedRed: 0.10, green: 0.35, blue: 0.20, alpha: 0.15)
        case .softBlue:
            return NSColor(calibratedRed: 0.08, green: 0.28, blue: 0.48, alpha: 0.15)
        }
    }
}

public extension Notification.Name {
    static let editorFontStyleDidChange = Notification.Name("TextPlusPlus_EditorFontStyleDidChange")
    static let appThemeDidChange = Notification.Name("TextPlusPlus_AppThemeDidChange")
}

public struct DocumentSessionItem: Codable {
    public let path: String
    public let cursorLocation: Int
    public let cursorLength: Int

    public init(path: String, cursorLocation: Int, cursorLength: Int) {
        self.path = path
        self.cursorLocation = cursorLocation
        self.cursorLength = cursorLength
    }
}

public struct SessionState: Codable {
    public let storagePath: String
    public let openDocuments: [DocumentSessionItem]
    public let activeIndex: Int

    public init(storagePath: String, openDocuments: [DocumentSessionItem], activeIndex: Int) {
        self.storagePath = storagePath
        self.openDocuments = openDocuments
        self.activeIndex = activeIndex
    }
}

public final class StorageManager {
    public static let shared = StorageManager()

    private let userDefaultsKey = "TextPlusPlus_StorageDirectoryPath"
    private let globalSessionKey = "TextPlusPlus_LastSessionState"
    private let editorFontKey = "TextPlusPlus_EditorFontStyle"
    private let appThemeKey = "TextPlusPlus_AppTheme"
    private let alwaysWhiteDocKey = "TextPlusPlus_AlwaysWhiteDocumentBackground"

    private var scopedSessionKey: String {
        return "TextPlusPlus_SessionState_" + storageDirectoryURL.path
    }

    public var onStorageDirectoryChanged: ((URL) -> Void)?

    public var editorFontStyle: EditorFontStyle {
        get {
            if let raw = UserDefaults.standard.string(forKey: editorFontKey),
               let style = EditorFontStyle(rawValue: raw) {
                return style
            }
            return .defaultFont
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: editorFontKey)
            NotificationCenter.default.post(name: .editorFontStyleDidChange, object: newValue)
        }
    }

    public var appTheme: AppTheme {
        get {
            if let raw = UserDefaults.standard.string(forKey: appThemeKey),
               let theme = AppTheme(rawValue: raw) {
                return theme
            }
            return .dark
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: appThemeKey)
            applyAppearance()
            NotificationCenter.default.post(name: .appThemeDidChange, object: newValue)
        }
    }

    public var alwaysWhiteDocumentBackground: Bool {
        get {
            return UserDefaults.standard.bool(forKey: alwaysWhiteDocKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: alwaysWhiteDocKey)
            NotificationCenter.default.post(name: .appThemeDidChange, object: appTheme)
        }
    }

    public var isDocumentDark: Bool {
        return appTheme == .dark && !alwaysWhiteDocumentBackground
    }

    public var effectiveEditorBackground: NSColor {
        if alwaysWhiteDocumentBackground {
            return AppTheme.light.editorBackground // #FFFFFF Pure White
        }
        return appTheme.editorBackground
    }

    public var effectiveEditorText: NSColor {
        if alwaysWhiteDocumentBackground {
            return AppTheme.light.editorText // #1C212B Deep Ink
        }
        return appTheme.editorText
    }

    public var effectiveCursorColor: NSColor {
        if alwaysWhiteDocumentBackground && appTheme == .dark {
            return AppTheme.light.cursorColor // #007AFF Apple Blue on white paper
        }
        return appTheme.cursorColor
    }

    public var effectiveSelectedTextBackground: NSColor {
        if alwaysWhiteDocumentBackground && appTheme == .dark {
            return AppTheme.light.selectedTextBackground
        }
        return appTheme.selectedTextBackground
    }

    public func applyAppearance() {
        NSApp.appearance = appTheme.appearance
    }

    private init() {
        ensureDirectoryExists(url: storageDirectoryURL)
    }

    public var storageDirectoryURL: URL {
        get {
            if let savedPath = UserDefaults.standard.string(forKey: userDefaultsKey) {
                let url = URL(fileURLWithPath: savedPath)
                var isDir: ObjCBool = false
                if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue {
                    return url
                }
            }

            // Default: "saved_files" inside the folder where the program/bundle is located
            let appFolder = Bundle.main.bundleURL.deletingLastPathComponent()
            let defaultURL = appFolder.appendingPathComponent("saved_files")
            ensureDirectoryExists(url: defaultURL)
            return defaultURL
        }
        set {
            UserDefaults.standard.set(newValue.path, forKey: userDefaultsKey)
            ensureDirectoryExists(url: newValue)
            onStorageDirectoryChanged?(newValue)
        }
    }

    public func ensureDirectoryExists(url: URL) {
        if !FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
    }

    public func chooseCustomDirectory(window: NSWindow, completion: @escaping (URL) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "Select Folder"
        panel.message = "Choose default folder to save Text++ files"
        panel.directoryURL = storageDirectoryURL

        panel.beginSheetModal(for: window) { [weak self] response in
            guard response == .OK, let url = panel.url else { return }
            self?.storageDirectoryURL = url
            completion(url)
        }
    }

    @discardableResult
    public func saveDocument(_ doc: DocumentItem) -> Bool {
        let targetURL: URL
        if let existingURL = doc.fileURL {
            targetURL = existingURL
        } else {
            targetURL = storageDirectoryURL.appendingPathComponent(doc.title)
        }

        // Ensure parent directory exists (even for deep subfolders)
        ensureDirectoryExists(url: targetURL.deletingLastPathComponent())

        do {
            try doc.text.write(to: targetURL, atomically: true, encoding: .utf8)
            doc.fileURL = targetURL
            doc.title = targetURL.lastPathComponent
            doc.isDirty = false
            return true
        } catch {
            print("Failed to save document \(doc.title): \(error)")
            return false
        }
    }

    public func autoSaveAll(documents: [DocumentItem]) {
        for doc in documents {
            // Save if dirty or if not yet saved on disk
            if doc.isDirty || doc.fileURL == nil {
                saveDocument(doc)
            }
        }
    }

    // MARK: - Session State Persistence
    public func saveSession(documents: [DocumentItem], activeIndex: Int) {
        let items: [DocumentSessionItem] = documents.compactMap { doc in
            guard let url = doc.fileURL else { return nil }
            return DocumentSessionItem(
                path: url.path,
                cursorLocation: doc.cursorRange.location,
                cursorLength: doc.cursorRange.length
            )
        }

        let state = SessionState(
            storagePath: storageDirectoryURL.path,
            openDocuments: items,
            activeIndex: max(0, min(activeIndex, max(0, items.count - 1)))
        )

        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: scopedSessionKey)
            UserDefaults.standard.set(data, forKey: globalSessionKey)
        }
    }

    public func loadSession() -> SessionState? {
        if let data = UserDefaults.standard.data(forKey: scopedSessionKey),
           let state = try? JSONDecoder().decode(SessionState.self, from: data) {
            return state
        }
        if let data = UserDefaults.standard.data(forKey: globalSessionKey),
           let state = try? JSONDecoder().decode(SessionState.self, from: data) {
            return state
        }
        return nil
    }

    public func clearSession() {
        UserDefaults.standard.removeObject(forKey: scopedSessionKey)
        UserDefaults.standard.removeObject(forKey: globalSessionKey)
    }

    // MARK: - Folder Expansion State Persistence
    private func expandedFoldersKey(for rootURL: URL) -> String {
        return "TextPlusPlus_ExpandedFolders_" + rootURL.standardizedFileURL.path
    }

    public func loadExpandedFolders(for rootURL: URL) -> Set<String>? {
        let key = expandedFoldersKey(for: rootURL)
        if let array = UserDefaults.standard.stringArray(forKey: key) {
            return Set(array)
        }
        return nil
    }

    public func saveExpandedFolders(_ paths: Set<String>, for rootURL: URL) {
        let key = expandedFoldersKey(for: rootURL)
        UserDefaults.standard.set(Array(paths), forKey: key)
    }
}

