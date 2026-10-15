import AppKit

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

    private var scopedSessionKey: String {
        return "TextPlusPlus_SessionState_" + storageDirectoryURL.path
    }

    public var onStorageDirectoryChanged: ((URL) -> Void)?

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

