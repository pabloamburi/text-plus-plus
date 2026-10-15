import Foundation

public final class DocumentItem: Identifiable, Equatable {
    public let id: UUID
    public var title: String
    public var fileURL: URL?
    public var text: String
    public var isDirty: Bool
    public var undoManager: UndoManager
    public var cursorRange: NSRange

    public var language: SyntaxLanguage {
        return SyntaxLanguage.detect(for: fileURL, title: title)
    }

    public init(untitledNumber: Int) {
        self.id = UUID()
        self.title = "Untitled-\(untitledNumber).txt"
        self.fileURL = nil
        self.text = ""
        self.isDirty = false
        self.undoManager = UndoManager()
        self.cursorRange = NSRange(location: 0, length: 0)
    }

    public init(fileURL: URL, content: String) {
        self.id = UUID()
        self.title = fileURL.lastPathComponent
        self.fileURL = fileURL
        self.text = content
        self.isDirty = false
        self.undoManager = UndoManager()
        self.cursorRange = NSRange(location: 0, length: 0)
    }

    public static func == (lhs: DocumentItem, rhs: DocumentItem) -> Bool {
        return lhs.id == rhs.id
    }
}

