import Foundation

public struct EditorStats: Equatable {
    public var line: Int = 1
    public var column: Int = 1
    public var totalLines: Int = 1
    public var wordCount: Int = 0
    public var characterCount: Int = 0
    public var selectedCharacters: Int = 0

    public init(line: Int = 1, column: Int = 1, totalLines: Int = 1, wordCount: Int = 0, characterCount: Int = 0, selectedCharacters: Int = 0) {
        self.line = line
        self.column = column
        self.totalLines = totalLines
        self.wordCount = wordCount
        self.characterCount = characterCount
        self.selectedCharacters = selectedCharacters
    }
}

