import AppKit

public struct SyntaxTheme {
    public static let shared = SyntaxTheme()

    // MARK: - Dynamic Color Helper (Dark & Light Mode adaptive)
    private static func dynamicColor(dark: NSColor, light: NSColor) -> NSColor {
        if #available(macOS 10.15, *) {
            return NSColor(name: nil) { appearance in
                let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                return isDark ? dark : light
            }
        } else {
            return dark
        }
    }

    // Default editor text
    public let defaultText: NSColor = .textColor

    // XML Tag Brackets (<, </, >, />)
    public let tagDelimiter: NSColor = dynamicColor(
        dark: NSColor(calibratedRed: 0.55, green: 0.55, blue: 0.55, alpha: 1.0),
        light: NSColor(calibratedRed: 0.45, green: 0.45, blue: 0.45, alpha: 1.0)
    )

    // XML Tag Name (<book>, </book>)
    public let tagName: NSColor = dynamicColor(
        dark: NSColor(calibratedRed: 0.35, green: 0.78, blue: 0.98, alpha: 1.0), // Vibrant cyan/blue
        light: NSColor(calibratedRed: 0.12, green: 0.42, blue: 0.78, alpha: 1.0)  // Royal blue
    )

    // XML Attribute Name (id="...", category="...")
    public let attributeName: NSColor = dynamicColor(
        dark: NSColor(calibratedRed: 0.61, green: 0.86, blue: 0.99, alpha: 1.0), // Light sky blue
        light: NSColor(calibratedRed: 0.65, green: 0.35, blue: 0.10, alpha: 1.0)  // Warm bronze / brown
    )

    // XML Attribute Equals (=)
    public let attributeEquals: NSColor = dynamicColor(
        dark: NSColor(calibratedRed: 0.80, green: 0.80, blue: 0.80, alpha: 1.0),
        light: NSColor(calibratedRed: 0.30, green: 0.30, blue: 0.30, alpha: 1.0)
    )

    // XML Attribute Value ("...", '...')
    public let attributeValue: NSColor = dynamicColor(
        dark: NSColor(calibratedRed: 0.85, green: 0.57, blue: 0.47, alpha: 1.0), // Warm terracotta / coral
        light: NSColor(calibratedRed: 0.78, green: 0.22, blue: 0.18, alpha: 1.0)  // Ruby red
    )

    // XML Comments (<!-- ... -->)
    public let comment: NSColor = dynamicColor(
        dark: NSColor(calibratedRed: 0.42, green: 0.65, blue: 0.42, alpha: 1.0), // Sage green
        light: NSColor(calibratedRed: 0.25, green: 0.55, blue: 0.25, alpha: 1.0)  // Forest green
    )

    // XML CDATA (<![CDATA[ ... ]]>)
    public let cdata: NSColor = dynamicColor(
        dark: NSColor(calibratedRed: 0.78, green: 0.55, blue: 0.82, alpha: 1.0), // Lavender purple
        light: NSColor(calibratedRed: 0.52, green: 0.22, blue: 0.68, alpha: 1.0)  // Deep purple
    )

    // XML Processing Instruction (<?xml ... ?>)
    public let processingInstruction: NSColor = dynamicColor(
        dark: NSColor(calibratedRed: 0.78, green: 0.55, blue: 0.82, alpha: 1.0),
        light: NSColor(calibratedRed: 0.52, green: 0.22, blue: 0.68, alpha: 1.0)
    )

    // XML DOCTYPE (<!DOCTYPE ... >)
    public let doctype: NSColor = dynamicColor(
        dark: NSColor(calibratedRed: 0.78, green: 0.55, blue: 0.82, alpha: 1.0),
        light: NSColor(calibratedRed: 0.52, green: 0.22, blue: 0.68, alpha: 1.0)
    )

    // XML Entities (&amp;, &#123;)
    public let entity: NSColor = dynamicColor(
        dark: NSColor(calibratedRed: 0.95, green: 0.78, blue: 0.35, alpha: 1.0), // Golden amber
        light: NSColor(calibratedRed: 0.75, green: 0.45, blue: 0.05, alpha: 1.0)  // Dark amber
    )

    public func color(for tokenType: XMLTokenType) -> NSColor {
        switch tokenType {
        case .comment: return comment
        case .cdata: return cdata
        case .processingInstruction: return processingInstruction
        case .doctype: return doctype
        case .tagDelimiter: return tagDelimiter
        case .tagName: return tagName
        case .attributeName: return attributeName
        case .attributeEquals: return attributeEquals
        case .attributeValue: return attributeValue
        case .entity: return entity
        }
    }
}

