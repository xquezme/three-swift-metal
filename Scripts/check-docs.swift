// Ensures every documentation code example pairs a js fence with an adjacent swift fence.
// Scans Swift documentation comments and the Markdown under docs/docs and
// docs/versioned_docs. Titled declaration fences are not examples and are ignored.
// Usage: swift Scripts/check-docs.swift

import Foundation

let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
let fm = FileManager.default
var errors: [String] = []
var pairCount = 0
var fileCount = 0

struct Fence {
    let language: String
    let line: Int
}

func relativePath(_ url: URL) -> String {
    url.path.replacingOccurrences(of: root.path + "/", with: "")
}

func isTypeScript(_ language: String) -> Bool {
    language == "ts" || language == "typescript"
}

func checkFences(_ fences: [Fence], label: String) {
    var index = 0
    while index < fences.count {
        let fence = fences[index]
        if fence.language == "js" {
            let nextIndex = index + 1
            if nextIndex < fences.count, isTypeScript(fences[nextIndex].language) {
                guard nextIndex + 1 < fences.count, fences[nextIndex + 1].language == "swift" else {
                    errors.append(
                        "\(label):\(fences[nextIndex].line): TypeScript example must be followed by a swift example"
                    )
                    index = nextIndex + 1
                    continue
                }
                pairCount += 1
                index += 3
                continue
            }
            if nextIndex < fences.count, fences[nextIndex].language == "swift" {
                pairCount += 1
                index += 2
                continue
            }
            errors.append(
                "\(label):\(fence.line): js example must be immediately followed by a TypeScript or swift example"
            )
            index += 1
        } else if isTypeScript(fence.language) {
            if index == 0 || fences[index - 1].language != "js" {
                errors.append("\(label):\(fence.line): TypeScript example must be preceded by a js example")
            }
            if index + 1 >= fences.count || fences[index + 1].language != "swift" {
                errors.append("\(label):\(fence.line): TypeScript example must be followed by a swift example")
            }
            index += 1
        } else if fence.language == "swift" {
            if index == 0 {
                errors.append("\(label):\(fence.line): swift example must be preceded by a js example")
            } else {
                let previous = fences[index - 1].language
                let valid =
                    previous == "js" || (isTypeScript(previous) && index >= 2 && fences[index - 2].language == "js")
                if !valid {
                    errors.append("\(label):\(fence.line): swift example must be preceded by a js example")
                }
            }
            index += 1
        } else {
            index += 1
        }
    }
}

func fencesInMarkdown(_ text: String) -> [Fence] {
    var result: [Fence] = []
    var inFence = false
    let lines = text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
    for (index, line) in lines.enumerated() {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasPrefix("```") else { continue }
        if inFence {
            inFence = false
            continue
        }
        inFence = true
        let language = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces)
        result.append(Fence(language: language, line: index + 1))
    }
    return result
}

func fencesInDocComments(_ text: String) -> [Fence] {
    var result: [Fence] = []
    var inFence = false
    let lines = text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
    for (index, line) in lines.enumerated() {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasPrefix("///") else { continue }
        let content = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces)
        guard content.hasPrefix("```") else { continue }
        if inFence {
            inFence = false
            continue
        }
        inFence = true
        let language = String(content.dropFirst(3)).trimmingCharacters(in: .whitespaces)
        result.append(Fence(language: language, line: index + 1))
    }
    return result
}

func urls(under directory: URL, extensions: Set<String>) -> [URL] {
    guard let enumerator = fm.enumerator(at: directory, includingPropertiesForKeys: nil) else { return [] }
    return enumerator.compactMap { $0 as? URL }
        .filter { extensions.contains($0.pathExtension) }
        .sorted { $0.path < $1.path }
}

let sourcesRoot = root.appendingPathComponent("Sources")
for url in urls(under: sourcesRoot, extensions: ["swift"]) {
    fileCount += 1
    let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
    checkFences(fencesInDocComments(text), label: relativePath(url))
}

for relative in ["docs/docs", "docs/versioned_docs"] {
    let directory = root.appendingPathComponent(relative)
    guard fm.fileExists(atPath: directory.path) else { continue }
    for url in urls(under: directory, extensions: ["md", "mdx"]) {
        fileCount += 1
        let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        checkFences(fencesInMarkdown(text), label: relativePath(url))
    }
}

if errors.isEmpty {
    print("Docs check passed: \(pairCount) paired examples across \(fileCount) files")
} else {
    for error in errors { print("ERROR: \(error)") }
    exit(1)
}
