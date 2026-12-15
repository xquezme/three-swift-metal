import Foundation

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

let arguments = Array(CommandLine.arguments.dropFirst())
guard arguments.count == 1 else {
    fail("Usage: swift Scripts/release-notes.swift <version>")
}

var version = arguments[0]
if version.hasPrefix("v") {
    version.removeFirst()
}

let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
let changelogURL = root.appendingPathComponent("CHANGELOG.md")
guard let changelog = try? String(contentsOf: changelogURL, encoding: .utf8) else {
    fail("Unable to read CHANGELOG.md")
}

let lines = changelog.components(separatedBy: "\n")
let heading = "## [\(version)]"
guard let start = lines.firstIndex(where: { $0.hasPrefix(heading) }) else {
    fail("CHANGELOG.md has no entry for \(version)")
}

var end = lines.count
for index in (start + 1)..<lines.count where lines[index].hasPrefix("## [") {
    end = index
    break
}

let body = lines[(start + 1)..<end]
    .joined(separator: "\n")
    .trimmingCharacters(in: .whitespacesAndNewlines)
guard !body.isEmpty else {
    fail("CHANGELOG.md entry for \(version) is empty")
}

print(body)
