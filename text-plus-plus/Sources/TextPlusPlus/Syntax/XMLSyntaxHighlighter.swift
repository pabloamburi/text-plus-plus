import Foundation

public enum XMLTokenType: String {
    case comment
    case cdata
    case processingInstruction
    case doctype
    case tagDelimiter
    case tagName
    case attributeName
    case attributeValue
    case attributeEquals
    case entity
}

public struct SyntaxToken {
    public let range: NSRange
    public let type: XMLTokenType

    public init(range: NSRange, type: XMLTokenType) {
        self.range = range
        self.type = type
    }
}

public final class XMLParserLexer {
    public static func tokenize(text: String) -> [SyntaxToken] {
        let nsString = text as NSString
        let length = nsString.length
        if length == 0 { return [] }

        var tokens: [SyntaxToken] = []
        tokens.reserveCapacity(max(16, length / 12))

        var index = 0

        func isNameStartChar(_ ch: unichar) -> Bool {
            return (ch >= 0x41 && ch <= 0x5A) || // A-Z
                   (ch >= 0x61 && ch <= 0x7A) || // a-z
                   ch == 0x5F || ch == 0x3A      // _, :
        }

        func isNameChar(_ ch: unichar) -> Bool {
            return isNameStartChar(ch) ||
                   (ch >= 0x30 && ch <= 0x39) || // 0-9
                   ch == 0x2D || ch == 0x2E      // -, .
        }

        func isWhitespace(_ ch: unichar) -> Bool {
            return ch == 0x20 || ch == 0x09 || ch == 0x0A || ch == 0x0D
        }

        while index < length {
            let ch = nsString.character(at: index)

            if ch == 0x3C { // '<'
                let start = index
                index += 1

                if index < length {
                    let next = nsString.character(at: index)

                    // 1. Comment <!--
                    if next == 0x21 && index + 2 < length &&
                       nsString.character(at: index + 1) == 0x2D &&
                       nsString.character(at: index + 2) == 0x2D {
                        index += 3
                        let endRange = (index < length) ? NSRange(location: index, length: length - index) : NSRange(location: 0, length: 0)
                        let found = nsString.range(of: "-->", options: [], range: endRange)
                        if found.location != NSNotFound {
                            index = found.location + found.length
                        } else {
                            index = length
                        }
                        tokens.append(SyntaxToken(range: NSRange(location: start, length: index - start), type: .comment))
                        continue
                    }

                    // 2. CDATA <![CDATA[
                    if next == 0x21 && index + 7 < length {
                        let cdataPrefix = nsString.substring(with: NSRange(location: index - 1, length: 9))
                        if cdataPrefix == "<![CDATA[" {
                            index += 8
                            let endRange = NSRange(location: index, length: length - index)
                            let found = nsString.range(of: "]]>", options: [], range: endRange)
                            if found.location != NSNotFound {
                                index = found.location + found.length
                            } else {
                                index = length
                            }
                            tokens.append(SyntaxToken(range: NSRange(location: start, length: index - start), type: .cdata))
                            continue
                        }
                    }

                    // 3. DOCTYPE or declaration <!DOCTYPE ... >
                    if next == 0x21 {
                        index += 1
                        while index < length && nsString.character(at: index) != 0x3E {
                            index += 1
                        }
                        if index < length && nsString.character(at: index) == 0x3E {
                            index += 1
                        }
                        tokens.append(SyntaxToken(range: NSRange(location: start, length: index - start), type: .doctype))
                        continue
                    }

                    // 4. Processing Instruction <?xml ... ?>
                    if next == 0x3F { // '?'
                        index += 1
                        let endRange = NSRange(location: index, length: length - index)
                        let found = nsString.range(of: "?>", options: [], range: endRange)
                        if found.location != NSNotFound {
                            index = found.location + found.length
                        } else {
                            index = length
                        }
                        tokens.append(SyntaxToken(range: NSRange(location: start, length: index - start), type: .processingInstruction))
                        continue
                    }

                    // 5. Closing tag </...
                    if next == 0x2F { // '/'
                        index += 1
                        tokens.append(SyntaxToken(range: NSRange(location: start, length: 2), type: .tagDelimiter))
                    } else {
                        // Opening tag <...
                        tokens.append(SyntaxToken(range: NSRange(location: start, length: 1), type: .tagDelimiter))
                    }

                    // Skip whitespace before tag name
                    while index < length && isWhitespace(nsString.character(at: index)) {
                        index += 1
                    }

                    // Tag Name
                    let nameStart = index
                    while index < length && isNameChar(nsString.character(at: index)) {
                        index += 1
                    }
                    if index > nameStart {
                        tokens.append(SyntaxToken(range: NSRange(location: nameStart, length: index - nameStart), type: .tagName))
                    }

                    // Scan inside tag (attributes until '>' or '/>')
                    while index < length {
                        while index < length && isWhitespace(nsString.character(at: index)) {
                            index += 1
                        }
                        if index >= length { break }

                        let c = nsString.character(at: index)
                        if c == 0x3E { // '>'
                            tokens.append(SyntaxToken(range: NSRange(location: index, length: 1), type: .tagDelimiter))
                            index += 1
                            break
                        }

                        if c == 0x2F && index + 1 < length && nsString.character(at: index + 1) == 0x3E { // '/>'
                            tokens.append(SyntaxToken(range: NSRange(location: index, length: 2), type: .tagDelimiter))
                            index += 2
                            break
                        }

                        if c == 0x2F { // stray '/'
                            tokens.append(SyntaxToken(range: NSRange(location: index, length: 1), type: .tagDelimiter))
                            index += 1
                            continue
                        }

                        // Attribute name
                        let attrStart = index
                        while index < length && isNameChar(nsString.character(at: index)) {
                            index += 1
                        }
                        if index > attrStart {
                            tokens.append(SyntaxToken(range: NSRange(location: attrStart, length: index - attrStart), type: .attributeName))
                        }

                        // Skip whitespace before '='
                        while index < length && isWhitespace(nsString.character(at: index)) {
                            index += 1
                        }

                        if index < length && nsString.character(at: index) == 0x3D { // '='
                            tokens.append(SyntaxToken(range: NSRange(location: index, length: 1), type: .attributeEquals))
                            index += 1

                            // Skip whitespace before quote
                            while index < length && isWhitespace(nsString.character(at: index)) {
                                index += 1
                            }

                            if index < length {
                                let quote = nsString.character(at: index)
                                if quote == 0x22 || quote == 0x27 { // '"' or '\''
                                    let valStart = index
                                    index += 1
                                    while index < length {
                                        let valChar = nsString.character(at: index)
                                        if valChar == quote {
                                            index += 1
                                            break
                                        }
                                        if valChar == 0x0A || valChar == 0x3E { // line break or unclosed tag delimiter
                                            break
                                        }
                                        index += 1
                                    }
                                    tokens.append(SyntaxToken(range: NSRange(location: valStart, length: index - valStart), type: .attributeValue))
                                }
                            }
                        } else {
                            if index == attrStart {
                                // Prevent infinite loop on unexpected character
                                index += 1
                            }
                        }
                    }
                    continue
                }
            } else if ch == 0x26 { // '&' entity
                let entStart = index
                index += 1
                while index < length && index - entStart < 12 {
                    let ec = nsString.character(at: index)
                    if ec == 0x3B { // ';'
                        index += 1
                        tokens.append(SyntaxToken(range: NSRange(location: entStart, length: index - entStart), type: .entity))
                        break
                    }
                    if isWhitespace(ec) || ec == 0x3C || ec == 0x26 {
                        break
                    }
                    index += 1
                }
                continue
            } else {
                index += 1
            }
        }

        return tokens
    }
}

