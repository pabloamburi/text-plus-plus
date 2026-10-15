import Foundation

public final class FileNode: NSObject {
    public let url: URL
    public let isDirectory: Bool
    public var name: String { url.lastPathComponent }
    public var children: [FileNode] = []
    public var isLoaded: Bool = false

    public init(url: URL, isDirectory: Bool) {
        self.url = url
        self.isDirectory = isDirectory
        super.init()
    }

    public func reloadChildren() {
        guard isDirectory else { return }
        let fm = FileManager.default
        let keys: [URLResourceKey] = [.isDirectoryKey, .nameKey]
        guard let urls = try? fm.contentsOfDirectory(at: url, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles]) else {
            children = []
            isLoaded = true
            return
        }

        children = urls.compactMap { fileURL -> FileNode? in
            let values = try? fileURL.resourceValues(forKeys: Set(keys))
            let isDir = values?.isDirectory ?? false
            let node = FileNode(url: fileURL, isDirectory: isDir)
            if isDir {
                node.reloadChildren()
            }
            return node
        }.sorted { a, b in
            if a.isDirectory != b.isDirectory {
                return a.isDirectory // Folders first
            }
            return a.name.localizedStandardCompare(b.name) == .orderedAscending
        }
        isLoaded = true
    }

    public func findNode(for targetURL: URL) -> FileNode? {
        if self.url.standardizedFileURL.path == targetURL.standardizedFileURL.path {
            return self
        }
        for child in children {
            if let found = child.findNode(for: targetURL) {
                return found
            }
        }
        return nil
    }
}

