// Verifies dependency policy, import whitelist, concurrency annotations, and a clean public tree.
// Usage: swift Scripts/check-package.swift

import Foundation

let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
let fm = FileManager.default
var errors: [String] = []

func read(_ url: URL) -> String {
    (try? String(contentsOf: url, encoding: .utf8)) ?? ""
}

func relativePath(_ url: URL) -> String {
    url.path.replacingOccurrences(of: root.path + "/", with: "")
}

func matches(of pattern: String, in text: String) -> [String] {
    guard let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) else { return [] }
    let ns = text as NSString
    return regex.matches(in: text, range: NSRange(location: 0, length: ns.length)).map {
        ns.substring(with: $0.range(at: $0.numberOfRanges > 1 ? 1 : 0))
    }
}

func swiftFiles(under directory: String) -> [URL] {
    guard let enumerator = fm.enumerator(at: root.appendingPathComponent(directory), includingPropertiesForKeys: nil)
    else { return [] }
    return enumerator.compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }.sorted { $0.path < $1.path }
}

let manifest = read(root.appendingPathComponent("Package.swift"))
let packageURLs = matches(of: #"\.package\(\s*url:\s*"([^"]+)""#, in: manifest)
if packageURLs != ["https://github.com/swiftlang/swift-syntax.git"] {
    errors.append("Package.swift: only swift-syntax may be a package dependency, found \(packageURLs)")
}
if !manifest.contains("exact: \"604.0.0\"") {
    errors.append("Package.swift: swift-syntax must be pinned exact 604.0.0")
}

let alwaysAllowed: Set<String> = [
    "Swift", "Foundation", "simd", "Metal", "MetalKit", "QuartzCore", "CoreGraphics",
    "ImageIO", "CoreVideo", "AVFoundation", "Accelerate", "os", "Synchronization",
    "Observation", "Testing", "XCTest", "CoreFoundation", "Dispatch", "CoreMedia",
    "UniformTypeIdentifiers", "AppKit", "UIKit", "SwiftUI", "Combine",
]
let macroModules: Set<String> = [
    "SwiftCompilerPlugin", "SwiftSyntax", "SwiftSyntaxBuilder", "SwiftSyntaxMacros",
    "SwiftDiagnostics", "SwiftSyntaxMacrosTestSupport", "SwiftParser",
]

var swiftFileCount = 0
for file in swiftFiles(under: "Sources") + swiftFiles(under: "Tests") {
    let rel = relativePath(file)
    let source = read(file)
    let components = rel.split(separator: "/").map(String.init)
    let scope = components.count > 2 ? components[1] : ""
    let importPattern = #"^\s*(?:(?:@testable|@_exported|@preconcurrency)\s+)*import\s+([A-Za-z_][A-Za-z0-9_]*)"#
    let lines = source.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
    for (index, line) in lines.enumerated() {
        guard let module = matches(of: importPattern, in: line).first else { continue }
        if alwaysAllowed.contains(module) || module.hasPrefix("Three") { continue }
        if macroModules.contains(module) && (scope == "ThreeMacrosPlugin" || scope == "ThreeMacrosTests") { continue }
        errors.append("\(rel):\(index + 1): import of '\(module)' is not in the allowed list")
    }
    if source.contains("@unchecked Sendable") && rel != "Sources/ThreeRenderMetal/MetalBox.swift" {
        errors.append("\(rel): @unchecked Sendable is only allowed in Sources/ThreeRenderMetal/MetalBox.swift")
    }
}

for file in swiftFiles(under: "Sources") {
    swiftFileCount += 1
    let rel = relativePath(file)
    if rel.hasPrefix("Sources/ThreeMacros") || rel.hasPrefix("Sources/ThreeSnapshotTesting") { continue }
    if rel.contains("ThreeMath") || rel.contains("ThreeCore") || rel.contains("ThreeRender") {
        continue
    }
}

let forbiddenExtensions: Set<String> = [
    "c", "cc", "cpp", "h", "hpp", "m", "mm", "js", "ts", "wasm", "rs", "py", "rb", "metal",
]
if let enumerator = fm.enumerator(at: root.appendingPathComponent("Sources"), includingPropertiesForKeys: nil) {
    for case let url as URL in enumerator {
        if url.hasDirectoryPath { continue }
        if forbiddenExtensions.contains(url.pathExtension) {
            errors.append("\(relativePath(url)): non-Swift source files are not allowed in Sources")
        }
    }
}

func gitTrackedFiles() -> [String] {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    process.arguments = ["git", "ls-files"]
    process.currentDirectoryURL = root
    let pipe = Pipe()
    process.standardOutput = pipe
    do {
        try process.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return String(decoding: data, as: UTF8.self).split(separator: "\n").map(String.init)
    } catch {
        return []
    }
}

let tracked = gitTrackedFiles()
let forbiddenTopLevel: Set<String> = [
    ".hermes", ".plans", ".claude", ".claude-plugin", ".codex", ".cursor", ".windsurf", ".work", ".build", "agent",
]
let forbiddenNames: Set<String> = ["Package.resolved"]
for path in tracked {
    let top = path.split(separator: "/").first.map(String.init) ?? path
    if forbiddenTopLevel.contains(top) { errors.append("tracked path is not allowed in the public tree: \(path)") }
    if forbiddenNames.contains(path) { errors.append("tracked path is not allowed in the public tree: \(path)") }
    let name = URL(fileURLWithPath: path).lastPathComponent
    if [".log", ".tmp", ".bak", ".orig", ".rej"].contains(URL(fileURLWithPath: path).pathExtension)
        || name == ".DS_Store"
    {
        errors.append("temporary file must not be tracked: \(path)")
    }
}
for required in [".gitignore", "LICENSE", "README.md", "Package.swift"] where !tracked.contains(required) {
    errors.append("required file is not tracked: \(required)")
}

if errors.isEmpty {
    print(
        "Package policy ok: 1 build-time dependency (swift-syntax 604.0.0), 0 runtime dependencies, \(swiftFileCount) source Swift files"
    )
} else {
    for error in errors { print("ERROR: \(error)") }
    exit(1)
}
