// Scans tracked public text and commit messages for attribution phrases we never publish.
// Usage: swift Scripts/check-public-text.swift

import Foundation

let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
let fm = FileManager.default

func run(_ executable: String, _ arguments: [String]) -> String {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: executable)
    process.arguments = arguments
    process.currentDirectoryURL = root
    let pipe = Pipe()
    process.standardOutput = pipe
    process.standardError = FileHandle.nullDevice
    do {
        try process.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return String(decoding: data, as: UTF8.self)
    } catch {
        return ""
    }
}

let tracked = run("/usr/bin/env", ["git", "ls-files"]).split(separator: "\n").map(String.init)
let textExtensions: Set<String> = ["md", "swift", "yml", "yaml", "json", "sh", "txt", ""]
let excludedPrefixes = ["skills/"]
let excludedFiles: Set<String> = ["THIRD_PARTY_NOTICES.md", "Scripts/check-public-text.swift"]

let patterns: [(String, NSRegularExpression)] = [
    (
        #"\b(AI|LLM|Claude|ChatGPT|Copilot|Codex|Cursor|Hermes)\b[^\n]*(generated|written|authored|assisted)"#,
        .caseInsensitive,
    ),
    (#"Co-Authored-By:[^\n]*(AI|Claude|GPT|Bot|Copilot|Codex|Cursor)"#, .caseInsensitive),
    (#"Generated with"#, .caseInsensitive),
    (#"🤖"#, []),
].compactMap { pattern, options in
    (try? NSRegularExpression(pattern: pattern, options: options)).map { (pattern, $0) }
}

var found = 0
func scan(_ label: String, _ text: String) {
    let ns = text as NSString
    for (_, regex) in patterns {
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        for match in matches {
            let line = ns.substring(with: match.range)
            print("ERROR: \(label): forbidden attribution phrase: \(line)")
            found += 1
        }
    }
}

for path in tracked {
    if excludedFiles.contains(path) || excludedPrefixes.contains(where: { path.hasPrefix($0) }) { continue }
    let ext = URL(fileURLWithPath: path).pathExtension.lowercased()
    guard textExtensions.contains(ext) else { continue }
    let url = root.appendingPathComponent(path)
    guard let data = try? Data(contentsOf: url), data.count < 2_000_000,
        let text = String(data: data, encoding: .utf8)
    else { continue }
    scan(path, text)
}

let log = run("/usr/bin/env", ["git", "log", "--format=%B%n---END---"])
scan("git log", log)

if found == 0 {
    print("Public text check passed: no attribution phrases")
} else {
    exit(1)
}
