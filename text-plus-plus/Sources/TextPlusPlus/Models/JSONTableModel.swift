import Foundation

public enum JSONCellValue {
    case string(String)
    case number(String, Double)
    case bool(Bool)
    case null
    case emptyObject
    case array([Any])

    public var isArray: Bool {
        if case .array = self { return true }
        return false
    }

    public var arrayItems: [Any]? {
        if case .array(let items) = self { return items }
        return nil
    }

    public var displayText: String {
        switch self {
        case .string(let s):
            return s
        case .number(let s, _):
            return s
        case .bool(let b):
            return b ? "true" : "false"
        case .null:
            return "null"
        case .emptyObject:
            return "{}"
        case .array(let items):
            if items.isEmpty {
                return "[] (0)"
            }
            let label = items.count == 1 ? "item" : "items"
            return "[\(items.count) \(label)] ▸"
        }
    }

    public var sortKey: String {
        switch self {
        case .string(let s): return s
        case .number(let s, _): return s
        case .bool(let b): return b ? "true" : "false"
        case .null: return ""
        case .emptyObject: return "{}"
        case .array(let items): return String(format: "%09d", items.count)
        }
    }
}

public struct JSONTableRow {
    public let originalIndex: Int
    public let cells: [String: JSONCellValue]
    public let rawValue: Any
}

public struct JSONTableData {
    public let columns: [String]
    public let rows: [JSONTableRow]

    public static func parse(jsonString: String) -> Result<JSONTableData, Error> {
        guard let data = jsonString.data(using: .utf8) else {
            return .failure(NSError(domain: "TextPlusPlus.JSON", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid UTF-8 text."]))
        }
        do {
            let root = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
            return .success(build(from: root))
        } catch {
            return .failure(error)
        }
    }

    public static func build(from value: Any) -> JSONTableData {
        if let array = value as? [Any] {
            return buildFromArray(array)
        } else if let dict = value as? [String: Any] {
            return buildFromSingleObject(dict)
        } else {
            let cell = classifyScalar(value)
            let row = JSONTableRow(originalIndex: 0, cells: ["value": cell], rawValue: value)
            return JSONTableData(columns: ["value"], rows: [row])
        }
    }

    private static func buildFromSingleObject(_ dict: [String: Any]) -> JSONTableData {
        var cells: [String: JSONCellValue] = [:]
        if dict.isEmpty {
            cells["value"] = .emptyObject
        } else {
            flattenObject(dict, prefix: "", into: &cells)
        }
        let columns = sortColumns(Array(cells.keys))
        let row = JSONTableRow(originalIndex: 0, cells: cells, rawValue: dict)
        return JSONTableData(columns: columns, rows: [row])
    }

    private static func buildFromArray(_ array: [Any]) -> JSONTableData {
        var columnSet = Set<String>()
        var rows: [JSONTableRow] = []
        rows.reserveCapacity(array.count)

        for (idx, element) in array.enumerated() {
            var cells: [String: JSONCellValue] = [:]
            if let dict = element as? [String: Any] {
                if dict.isEmpty {
                    cells["value"] = .emptyObject
                } else {
                    flattenObject(dict, prefix: "", into: &cells)
                }
            } else if let subArray = element as? [Any] {
                cells["value"] = .array(subArray)
            } else {
                cells["value"] = classifyScalar(element)
            }

            for key in cells.keys {
                columnSet.insert(key)
            }
            rows.append(JSONTableRow(originalIndex: idx, cells: cells, rawValue: element))
        }

        let columns = sortColumns(Array(columnSet))
        return JSONTableData(columns: columns, rows: rows)
    }

    /// Recursively flattens nested dictionary nodes into dot-separated column names (`parent.child`).
    /// Arrays are NOT flattened; they remain as `.array` cells so the user can navigate into them as sub-tables.
    private static func flattenObject(_ dict: [String: Any], prefix: String, into cells: inout [String: JSONCellValue]) {
        for (key, value) in dict {
            let columnName = prefix.isEmpty ? key : "\(prefix).\(key)"
            if let subDict = value as? [String: Any] {
                if subDict.isEmpty {
                    cells[columnName] = .emptyObject
                } else {
                    flattenObject(subDict, prefix: columnName, into: &cells)
                }
            } else if let subArray = value as? [Any] {
                cells[columnName] = .array(subArray)
            } else {
                cells[columnName] = classifyScalar(value)
            }
        }
    }

    private static func classifyScalar(_ value: Any) -> JSONCellValue {
        if value is NSNull {
            return .null
        }
        if let str = value as? String {
            return .string(str)
        }
        if let num = value as? NSNumber {
            // Distinguish Bool from numeric NSNumber in Foundation/ObjC bridging
            if CFGetTypeID(num) == CFBooleanGetTypeID() {
                return .bool(num.boolValue)
            }
            return .number(num.stringValue, num.doubleValue)
        }
        return .string(String(describing: value))
    }

    private static func sortColumns(_ keys: [String]) -> [String] {
        return keys.sorted { lhs, rhs in
            let lhsPriority = columnPriority(lhs)
            let rhsPriority = columnPriority(rhs)
            if lhsPriority != rhsPriority {
                return lhsPriority < rhsPriority
            }
            return lhs.localizedStandardCompare(rhs) == .orderedAscending
        }
    }

    private static func columnPriority(_ key: String) -> Int {
        switch key {
        case "_id": return 0
        case "id": return 1
        case "name": return 2
        default:
            // Top-level fields before deeply nested fields
            return key.contains(".") ? 10 : 5
        }
    }
}

public struct JSONTableLevel {
    public let title: String
    public let data: JSONTableData
}
