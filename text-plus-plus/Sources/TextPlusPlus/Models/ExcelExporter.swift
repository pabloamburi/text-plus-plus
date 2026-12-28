import Foundation

public final class ExcelExporter {
    /// Exports a JSON table (columns + visible rows) to a native Excel OpenXML (.xlsx) file.
    /// Zero external dependencies: builds valid OOXML files and archives them with macOS `/usr/bin/zip`.
    public static func exportToXLSX(
        columns: [String],
        rows: [JSONTableRow],
        sheetName: String,
        to destinationURL: URL
    ) throws {
        let fm = FileManager.default
        let tempDir = fm.temporaryDirectory.appendingPathComponent("TextPlusPlus_XLSX_\(UUID().uuidString)")
        let relsDir = tempDir.appendingPathComponent("_rels")
        let xlDir = tempDir.appendingPathComponent("xl")
        let xlRelsDir = xlDir.appendingPathComponent("_rels")
        let worksheetsDir = xlDir.appendingPathComponent("worksheets")

        defer {
            try? fm.removeItem(at: tempDir)
        }

        try fm.createDirectory(at: relsDir, withIntermediateDirectories: true)
        try fm.createDirectory(at: xlRelsDir, withIntermediateDirectories: true)
        try fm.createDirectory(at: worksheetsDir, withIntermediateDirectories: true)

        let safeSheetName = sanitizeSheetName(sheetName)

        // 1. [Content_Types].xml
        let contentTypesXML = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
            <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
            <Default Extension="xml" ContentType="application/xml"/>
            <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
            <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
            <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
        </Types>
        """
        try contentTypesXML.write(to: tempDir.appendingPathComponent("[Content_Types].xml"), atomically: true, encoding: .utf8)

        // 2. _rels/.rels
        let rootRelsXML = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
            <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
        </Relationships>
        """
        try rootRelsXML.write(to: relsDir.appendingPathComponent(".rels"), atomically: true, encoding: .utf8)

        // 3. xl/workbook.xml
        let workbookXML = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
            <sheets>
                <sheet name="\(escapeXML(safeSheetName))" sheetId="1" r:id="rId1"/>
            </sheets>
        </workbook>
        """
        try workbookXML.write(to: xlDir.appendingPathComponent("workbook.xml"), atomically: true, encoding: .utf8)

        // 4. xl/_rels/workbook.xml.rels
        let workbookRelsXML = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
            <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
            <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
        </Relationships>
        """
        try workbookRelsXML.write(to: xlRelsDir.appendingPathComponent("workbook.xml.rels"), atomically: true, encoding: .utf8)

        // 5. xl/styles.xml (style 0 = normal, style 1 = bold shaded header)
        let stylesXML = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
            <fonts count="2">
                <font>
                    <sz val="11"/>
                    <name val="Calibri"/>
                </font>
                <font>
                    <b/>
                    <sz val="11"/>
                    <color rgb="FF1C212B"/>
                    <name val="Calibri"/>
                </font>
            </fonts>
            <fills count="3">
                <fill><patternFill patternType="none"/></fill>
                <fill><patternFill patternType="gray125"/></fill>
                <fill>
                    <patternFill patternType="solid">
                        <fgColor rgb="FFEAF4FC"/>
                        <bgColor indexed="64"/>
                    </patternFill>
                </fill>
            </fills>
            <borders count="1">
                <border><left/><right/><top/><bottom/><diagonal/></border>
            </borders>
            <cellStyleXfs count="1">
                <xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>
            </cellStyleXfs>
            <cellXfs count="2">
                <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
                <xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/>
            </cellXfs>
        </styleSheet>
        """
        try stylesXML.write(to: xlDir.appendingPathComponent("styles.xml"), atomically: true, encoding: .utf8)

        // 6. xl/worksheets/sheet1.xml
        let sheetXML = buildWorksheetXML(columns: columns, rows: rows)
        try sheetXML.write(to: worksheetsDir.appendingPathComponent("sheet1.xml"), atomically: true, encoding: .utf8)

        // 7. Archive into .xlsx using macOS built-in /usr/bin/zip
        let tempZipURL = fm.temporaryDirectory.appendingPathComponent("TextPlusPlus_Export_\(UUID().uuidString).xlsx")
        defer {
            try? fm.removeItem(at: tempZipURL)
        }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/zip")
        process.currentDirectoryURL = tempDir
        process.arguments = ["-q", "-r", tempZipURL.path, "."]

        let errorPipe = Pipe()
        process.standardError = errorPipe

        try process.run()
        process.waitUntilExit()

        guard process.terminationStatus == 0 else {
            let errData = errorPipe.fileHandleForReading.readDataToEndOfFile()
            let errMsg = String(data: errData, encoding: .utf8) ?? "zip exited with status \(process.terminationStatus)"
            throw NSError(domain: "TextPlusPlus.ExcelExporter", code: Int(process.terminationStatus), userInfo: [
                NSLocalizedDescriptionKey: "Failed to package Excel archive: \(errMsg)"
            ])
        }

        if fm.fileExists(atPath: destinationURL.path) {
            try fm.removeItem(at: destinationURL)
        }
        try fm.moveItem(at: tempZipURL, to: destinationURL)
    }

    private static func buildWorksheetXML(columns: [String], rows: [JSONTableRow]) -> String {
        var xml = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
        <sheetViews>
            <sheetView tabSelected="1" workbookViewId="0">
                <pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>
            </sheetView>
        </sheetViews>
        """

        // Auto-fit column widths based on header + sample values
        if !columns.isEmpty {
            xml += "\n<cols>\n"
            let sampleLimit = min(rows.count, 100)
            for (colIdx, colName) in columns.enumerated() {
                var maxChars = colName.count
                for r in 0..<sampleLimit {
                    if let val = rows[r].cells[colName] {
                        let len = exportString(for: val).count
                        if len > maxChars { maxChars = len }
                    }
                }
                let width = min(max(Double(maxChars) + 3.0, 10.0), 48.0)
                let oneBased = colIdx + 1
                xml += "<col min=\"\(oneBased)\" max=\"\(oneBased)\" width=\"\(String(format: "%.1f", width))\" customWidth=\"1\"/>\n"
            }
            xml += "</cols>\n"
        }

        xml += "<sheetData>\n"

        // Row 1: Headers
        xml += "<row r=\"1\">\n"
        for (colIdx, colName) in columns.enumerated() {
            let ref = "\(columnLetters(for: colIdx))1"
            xml += "<c r=\"\(ref)\" s=\"1\" t=\"inlineStr\"><is><t>\(escapeXML(colName))</t></is></c>"
        }
        xml += "\n</row>\n"

        // Data rows (starting at Excel row 2)
        for (rowIdx, row) in rows.enumerated() {
            let excelRow = rowIdx + 2
            xml += "<row r=\"\(excelRow)\">"
            for (colIdx, colName) in columns.enumerated() {
                guard let val = row.cells[colName] else { continue }
                let ref = "\(columnLetters(for: colIdx))\(excelRow)"

                switch val {
                case .number(let numStr, _):
                    xml += "<c r=\"\(ref)\"><v>\(numStr)</v></c>"
                case .bool(let b):
                    xml += "<c r=\"\(ref)\" t=\"b\"><v>\(b ? "1" : "0")</v></c>"
                case .null:
                    break // Leave cell blank for JSON null
                case .emptyObject:
                    xml += "<c r=\"\(ref)\" t=\"inlineStr\"><is><t>{}</t></is></c>"
                case .string(let s):
                    xml += "<c r=\"\(ref)\" t=\"inlineStr\"><is><t>\(escapeXML(s))</t></is></c>"
                case .array:
                    let serialized = exportString(for: val)
                    xml += "<c r=\"\(ref)\" t=\"inlineStr\"><is><t>\(escapeXML(serialized))</t></is></c>"
                }
            }
            xml += "</row>\n"
        }

        xml += "</sheetData>\n"

        // Add AutoFilter on header row if there are columns
        if !columns.isEmpty {
            let lastCol = columnLetters(for: columns.count - 1)
            let lastRow = max(1, rows.count + 1)
            xml += "<autoFilter ref=\"A1:\(lastCol)\(lastRow)\"/>\n"
        }

        xml += "</worksheet>"
        return xml
    }

    private static func exportString(for value: JSONCellValue) -> String {
        switch value {
        case .string(let s): return s
        case .number(let s, _): return s
        case .bool(let b): return b ? "true" : "false"
        case .null: return ""
        case .emptyObject: return "{}"
        case .array(let items):
            if items.isEmpty { return "[]" }
            if JSONSerialization.isValidJSONObject(items),
               let data = try? JSONSerialization.data(withJSONObject: items, options: []),
               let str = String(data: data, encoding: .utf8) {
                return str
            }
            return "[\(items.count) items]"
        }
    }

    /// Converts 0-based column index to Excel column letters (0 -> A, 25 -> Z, 26 -> AA, ...).
    private static func columnLetters(for index: Int) -> String {
        var n = index
        var result = ""
        while n >= 0 {
            let remainder = n % 26
            if let scalar = UnicodeScalar(65 + remainder) {
                result = String(Character(scalar)) + result
            }
            n = (n / 26) - 1
        }
        return result
    }

    /// Sanitizes worksheet name according to Excel rules (max 31 chars, no : \ / ? * [ ]).
    private static func sanitizeSheetName(_ name: String) -> String {
        let forbidden = CharacterSet(charactersIn: ":\\/?*[]")
        let cleaned = name.components(separatedBy: forbidden).joined(separator: "_")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let nonEmpty = cleaned.isEmpty ? "Sheet1" : cleaned
        return String(nonEmpty.prefix(31))
    }

    /// Escapes XML special characters and strips illegal XML 1.0 control characters.
    private static func escapeXML(_ text: String) -> String {
        var out = ""
        out.reserveCapacity(text.count)
        for scalar in text.unicodeScalars {
            switch scalar.value {
            case 0x26: out += "&amp;"
            case 0x3C: out += "&lt;"
            case 0x3E: out += "&gt;"
            case 0x22: out += "&quot;"
            case 0x27: out += "&apos;"
            case 0x09, 0x0A, 0x0D:
                out.unicodeScalars.append(scalar)
            case 0x00...0x1F:
                continue // strip invalid XML 1.0 control chars
            default:
                out.unicodeScalars.append(scalar)
            }
        }
        return out
    }
}
