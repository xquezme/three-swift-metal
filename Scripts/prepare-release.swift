import Foundation

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

let arguments = Array(CommandLine.arguments.dropFirst())
guard arguments.count == 1 || arguments.count == 3 else {
    fail("Usage: swift Scripts/prepare-release.swift <version> [--date YYYY-MM-DD]")
}

let version = arguments[0]
guard version.range(of: #"^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$"#, options: .regularExpression) != nil else {
    fail("Version must be SemVer without a leading v: X.Y.Z or X.Y.Z-prerelease")
}

let dateFormatter = DateFormatter()
dateFormatter.calendar = Calendar(identifier: .gregorian)
dateFormatter.locale = Locale(identifier: "en_US_POSIX")
dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)
dateFormatter.dateFormat = "yyyy-MM-dd"
let date: String
if arguments.count == 3 {
    guard arguments[1] == "--date" else {
        fail("Usage: swift Scripts/prepare-release.swift <version> [--date YYYY-MM-DD]")
    }
    date = arguments[2]
} else {
    date = dateFormatter.string(from: Date())
}

let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()

let changelogURL = root.appendingPathComponent("CHANGELOG.md")
guard let changelog = try? String(contentsOf: changelogURL, encoding: .utf8) else {
    fail("Unable to read CHANGELOG.md")
}

let releaseHeading = "## [\(version)]"
if changelog.contains(releaseHeading) {
    fail("CHANGELOG.md already contains an entry for \(version)")
}

let lines = changelog.components(separatedBy: "\n")
guard let unreleasedIndex = lines.firstIndex(where: { $0.hasPrefix("## [Unreleased]") }) else {
    fail("CHANGELOG.md is missing the ## [Unreleased] section")
}

var nextSectionIndex = lines.count
for index in (unreleasedIndex + 1)..<lines.count where lines[index].hasPrefix("## [") {
    nextSectionIndex = index
    break
}

let unreleasedBody = lines[(unreleasedIndex + 1)..<nextSectionIndex]
    .joined(separator: "\n")
    .trimmingCharacters(in: .whitespacesAndNewlines)
guard !unreleasedBody.isEmpty else {
    fail("CHANGELOG.md Unreleased section is empty; add delivered changes before preparing a release")
}

var updatedLines = Array(lines[..<unreleasedIndex])
updatedLines.append("## [Unreleased]")
updatedLines.append("")
updatedLines.append(releaseHeading + " - " + date)
updatedLines.append("")
updatedLines.append(unreleasedBody)
updatedLines.append("")
if nextSectionIndex < lines.count {
    updatedLines.append(contentsOf: lines[nextSectionIndex...])
}
let updatedChangelog = updatedLines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines) + "\n"
try updatedChangelog.write(to: changelogURL, atomically: true, encoding: .utf8)

let configURL = root.appendingPathComponent("docs/docusaurus.config.ts")
guard var config = try? String(contentsOf: configURL, encoding: .utf8) else {
    fail("Unable to read docs/docusaurus.config.ts")
}

guard let lastVersionRange = config.range(of: #"lastVersion: '[^']+'"#, options: .regularExpression) else {
    fail("docs/docusaurus.config.ts is missing docs.lastVersion")
}
config.replaceSubrange(lastVersionRange, with: "lastVersion: '\(version)'")

let versionEntry = "'\(version)':"
if !config.contains(versionEntry) {
    guard let versionsRange = config.range(of: "versions: {") else {
        fail("docs/docusaurus.config.ts is missing the docs.versions map")
    }
    guard
        let currentRange = config.range(
            of: "current: {",
            options: [],
            range: versionsRange.upperBound..<config.endIndex,
        )
    else {
        fail("docs/docusaurus.config.ts versions block is missing the current entry")
    }
    var depth = 1
    var scan = currentRange.upperBound
    var closingIndex: String.Index?
    while scan < config.endIndex {
        let character = config[scan]
        if character == "{" {
            depth += 1
        } else if character == "}" {
            depth -= 1
            if depth == 0 {
                closingIndex = scan
                break
            }
        }
        scan = config.index(after: scan)
    }
    guard let closingIndex else {
        fail("docs/docusaurus.config.ts current version entry is unbalanced")
    }
    var insertIndex = config.index(after: closingIndex)
    if insertIndex < config.endIndex && config[insertIndex] == "," {
        insertIndex = config.index(after: insertIndex)
    }
    let prefix = config[config.startIndex..<currentRange.lowerBound]
    let lineStart = prefix.lastIndex(of: "\n").map { config.index(after: $0) } ?? config.startIndex
    let indent = String(config[lineStart..<currentRange.lowerBound])
    let entry = "\n\(indent)'\(version)': {\n\(indent)  label: '\(version)',\n\(indent)},"
    config.insert(contentsOf: entry, at: insertIndex)
}
try config.write(to: configURL, atomically: true, encoding: .utf8)

print("Prepared CHANGELOG.md and docs/docusaurus.config.ts for \(version).")
