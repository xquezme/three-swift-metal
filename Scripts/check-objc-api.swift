// Checks Objective-C facade parity for public Swift API types.
// Usage: swift Scripts/check-objc-api.swift [--report]

import Foundation

let reportOnly = CommandLine.arguments.contains("--report")
let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
let fm = FileManager.default
let excludedTargets: Set<String> = [
    "ThreeMacros", "ThreeMacrosPlugin", "ThreeSnapshotTesting",
    "ThreeShaderTranspiler", "ThreeCodecs", "ThreeDSL",
]

func regexMatches(_ pattern: String, _ text: String) -> [String] {
    guard let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) else { return [] }
    let ns = text as NSString
    return regex.matches(in: text, range: NSRange(location: 0, length: ns.length)).map {
        ns.substring(with: $0.range(at: $0.numberOfRanges > 1 ? 1 : 0))
    }
}

var publicTypes: [String: String] = [:]
if let enumerator = fm.enumerator(at: root.appendingPathComponent("Sources"), includingPropertiesForKeys: nil) {
    for case let url as URL in enumerator where url.pathExtension == "swift" {
        let rel = url.path.replacingOccurrences(of: root.path + "/", with: "")
        let parts = rel.split(separator: "/").map(String.init)
        guard parts.count > 2, parts[1] != "ThreeObjC", !excludedTargets.contains(parts[1]) else { continue }
        let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        let pattern =
            #"^(?:@\w+(?:\([^)]*\))?\s+)*(?:public|open)\s+(?:final\s+|nonisolated\s+|@\w+\s+)*(?:class|struct|enum|actor|protocol|typealias)\s+([A-Za-z_][A-Za-z0-9_]*)"#
        for name in regexMatches(pattern, text) where publicTypes[name] == nil {
            publicTypes[name] = parts[1]
        }
    }
}

let aliases: [String: String] = [
    "MetalRenderer": "TSWRenderer",
    "WebGLRenderer": "TSWRenderer",
    "MetalRenderHost": "TSWMetalHost",
    "BufferGeometry": "TSWGeometry",
    "Material": "TSWMaterial",
    "Scene": "TSWScene",
    "Object3D": "TSWObject3D",
    "Vector3": "TSWVector3",
    "Vector2": "TSWVector2",
    "Vector4": "TSWVector4",
    "Matrix4": "TSWMatrix4",
    "Matrix3": "TSWMatrix3",
    "Quaternion": "TSWQuaternion",
    "Color": "TSWColor",
    "Box3": "TSWBox3",
    "Ray": "TSWRay",
    "Plane": "TSWPlane",
]

var wrappedSelectors: Set<String> = []
if let enumerator = fm.enumerator(
    at: root.appendingPathComponent("Sources/ThreeObjC"),
    includingPropertiesForKeys: nil,
) {
    for case let url as URL in enumerator where url.pathExtension == "swift" {
        let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        for part in text.components(separatedBy: "@objc(").dropFirst() {
            if let close = part.firstIndex(of: ")") {
                let name = String(part[..<close]).trimmingCharacters(in: .whitespacesAndNewlines)
                if name.hasPrefix("TSW") { wrappedSelectors.insert(name) }
            }
        }
    }
}

let missing = publicTypes.keys.filter { name in
    let expected = aliases[name] ?? "TSW\(name)"
    return !wrappedSelectors.contains(expected) && !wrappedSelectors.contains("TSW\(name)")
}.sorted()

let covered = publicTypes.count - missing.count
print("Objective-C API parity: \(covered)/\(publicTypes.count) public types covered (\(missing.count) missing)")
if !missing.isEmpty {
    for name in missing {
        print("MISSING: \(publicTypes[name] ?? "?") \(name) -> TSW\(name)")
    }
}
if !missing.isEmpty && !reportOnly {
    print("Objective-C API parity failed. Add TSW facades or use --report for an audit.")
    exit(1)
}
