import Foundation

public enum SyntaxLanguage: String, CaseIterable {
    case plainText = "Plain Text"
    case xml = "XML"
    case json = "JSON"

    public static func detect(for fileURL: URL?, title: String) -> SyntaxLanguage {
        let ext: String
        if let fileURL = fileURL {
            ext = fileURL.pathExtension.lowercased()
        } else if let dotIndex = title.lastIndex(of: ".") {
            ext = String(title[title.index(after: dotIndex)...]).lowercased()
        } else {
            ext = ""
        }

        switch ext {
        case "xml", "plist", "svg", "html", "htm", "xhtml", "xaml", "rss", "atom", "kml", "gpx", "config", "wsdl", "xsd", "csproj", "fsproj", "vbproj", "vcxproj", "storyboard", "xib":
            return .xml
        case "json", "geojson":
            return .json
        default:
            return .plainText
        }
    }
}

