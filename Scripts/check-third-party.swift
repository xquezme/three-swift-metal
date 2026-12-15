// Checks third-party notice revision and attribution fields.
// Usage: swift Scripts/check-third-party.swift

import Foundation

let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
let noticesURL = root.appendingPathComponent("THIRD_PARTY_NOTICES.md")
guard let notices = try? String(contentsOf: noticesURL, encoding: .utf8) else {
    print("ERROR: THIRD_PARTY_NOTICES.md is missing")
    exit(1)
}
let revisionPattern = #"^- Revision: ([0-9a-f]{40})$"#
let options = NSRegularExpression.Options.anchorsMatchLines
let regex = try NSRegularExpression(pattern: revisionPattern, options: options)
let ns = notices as NSString
let matches = regex.matches(in: notices, range: NSRange(location: 0, length: ns.length))
guard matches.count == 1, matches[0].numberOfRanges > 1 else {
    print("ERROR: THIRD_PARTY_NOTICES.md must contain one full 40-character Three.js revision")
    exit(1)
}
let revision = ns.substring(with: matches[0].range(at: 1))
guard notices.contains("## Three.js"), notices.contains("License: MIT") else {
    print("ERROR: THIRD_PARTY_NOTICES.md is missing the Three.js license entry")
    exit(1)
}
print("Third-party notices ok: Three.js revision \(revision)")
