// Verifies every public API type in migrated Three.js modules is listed in the migration skill mapping.
// Usage: swift Scripts/check-skill-coverage.swift

import Foundation

let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
let fm = FileManager.default
let excludedTargets: Set<String> = [
    "ThreeCodecs", "ThreeShaderTranspiler", "ThreeSnapshotTesting", "ThreeMacros", "ThreeMacrosPlugin", "ThreeDSL",
    "ThreeSwift",
]

func regexMatches(_ pattern: String, _ text: String) -> [String] {
    guard let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) else { return [] }
    let ns = text as NSString
    return regex.matches(in: text, range: NSRange(location: 0, length: ns.length)).map {
        ns.substring(with: $0.range(at: $0.numberOfRanges > 1 ? 1 : 0))
    }
}

var publicTypes: Set<String> = []
if let enumerator = fm.enumerator(at: root.appendingPathComponent("Sources"), includingPropertiesForKeys: nil) {
    for case let url as URL in enumerator where url.pathExtension == "swift" {
        let rel = url.path.replacingOccurrences(of: root.path + "/", with: "")
        let parts = rel.split(separator: "/").map(String.init)
        guard parts.count > 2, !excludedTargets.contains(parts[1]) else { continue }
        let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        let pattern =
            #"^public\s+(?:final\s+|nonisolated\s+|@\w+\s+)*(?:class|struct|enum|actor|protocol|typealias)\s+([A-Za-z_][A-Za-z0-9_]*)"#
        for name in regexMatches(pattern, text) { publicTypes.insert(name) }
    }
}

let mappingURL = root.appendingPathComponent("skills/three-swift/references/api-mapping.md")
let mapping = (try? String(contentsOf: mappingURL, encoding: .utf8)) ?? ""
let missing = publicTypes.filter { !mapping.contains($0) }.sorted()

if missing.isEmpty {
    print("Skill coverage ok: \(publicTypes.count) public API types mapped")
} else {
    for name in missing { print("ERROR: skill api-mapping.md is missing \(name)") }
    exit(1)
}
