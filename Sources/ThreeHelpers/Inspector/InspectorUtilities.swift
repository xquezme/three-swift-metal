import Foundation

private let inspectorStorageKey = "threejs-inspector"
private let inspectorRevision = "187"

/// Returns the stored inspector state for an identifier.
@MainActor
public func getItem(_ id: String) -> [String: Any] {
    guard let defaults = UserDefaults.standard.data(forKey: inspectorStorageKey),
        let data = try? JSONSerialization.jsonObject(with: defaults) as? [String: Any]
    else {
        return [:]
    }
    if data["version"] as? String != inspectorRevision {
        UserDefaults.standard.removeObject(forKey: inspectorStorageKey)
        return [:]
    }
    return data[id] as? [String: Any] ?? [:]
}

/// Stores or removes inspector state for an identifier.
@MainActor
public func setItem(_ id: String, _ state: [String: Any]?) {
    var data: [String: Any] = [:]
    if let stored = UserDefaults.standard.data(forKey: inspectorStorageKey),
        let decoded = try? JSONSerialization.jsonObject(with: stored) as? [String: Any]
    {
        data = decoded
    }
    if let state {
        data[id] = state
    } else {
        data.removeValue(forKey: id)
    }
    var settings = data["settings"] as? [String: Any] ?? [:]
    settings["storage"] = settings["storage"] ?? "native"
    data["settings"] = settings
    data["version"] = inspectorRevision
    if let encoded = try? JSONSerialization.data(withJSONObject: data) {
        UserDefaults.standard.set(encoded, forKey: inspectorStorageKey)
    }
}

/// Formats a byte count using binary size units.
public func formatBytes(_ bytes: Double, decimals: Int = 2) -> String {
    if bytes == 0 { return "0 Bytes" }
    let units = ["Bytes", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"]
    let index = min(Int(floor(log(bytes) / log(1024.0))), units.count - 1)
    let dm = max(decimals, 0)
    let value = (bytes / pow(1024.0, Double(index)))
    let rounded = (value * pow(10.0, Double(dm))).rounded() / pow(10.0, Double(dm))
    return "\(rounded) \(units[index])"
}

/// Inserts spaces before capital letters that follow lowercase letters or digits.
public func splitCamelCase(_ value: String) -> String {
    var result = ""
    var previous: Character?
    for character in value {
        if let previous, previous.isLowercase || previous.isNumber, character.isUppercase {
            result.append(" ")
        }
        result.append(character)
        previous = character
    }
    return result.trimmingCharacters(in: .whitespacesAndNewlines)
}

/// A native equivalent of an inspector value span holding display text.
@MainActor
public final class InspectorValueSpan {
    /// The span text content.
    public var text: String?

    /// Creates an empty value span.
    public init() {}
}

/// Creates an empty inspector value span.
@MainActor
public func createValueSpan() -> InspectorValueSpan {
    InspectorValueSpan()
}

/// Returns the text content of an inspector element.
@MainActor
public func getText(_ element: InspectorValueSpan?) -> String? {
    element?.text
}

/// Sets the text content of an inspector element when it changes.
@MainActor
public func setText(_ element: InspectorValueSpan?, _ text: String?) {
    if let element, element.text != text {
        element.text = text
    }
}

/// Splits a slash-separated path into a trimmed directory path and name.
public func splitPath(_ fullPath: String) -> (path: String, name: String) {
    guard let slash = fullPath.lastIndex(of: "/") else {
        return (path: "", name: fullPath.trimmingCharacters(in: .whitespacesAndNewlines))
    }
    let pathPart = String(fullPath[..<slash]).trimmingCharacters(in: .whitespacesAndNewlines)
    let namePart = String(fullPath[fullPath.index(after: slash)...]).trimmingCharacters(in: .whitespacesAndNewlines)
    return (path: pathPart, name: namePart)
}
