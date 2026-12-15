import Foundation
import ThreeMacros

/// Errors raised while assembling shader source from chunks.
enum ShaderAssemblerError: Error, Equatable, Sendable, CustomStringConvertible {
    /// An `#include <three:chunk>` line referenced a chunk that is not registered.
    case missingChunk(name: String, line: Int)
    /// A chunk includes itself directly or indirectly.
    case recursiveInclude(name: String, line: Int)

    var description: String {
        switch self {
        case .missingChunk(let name, let line):
            return "line \(line): shader chunk '\(name)' was not found"
        case .recursiveInclude(let name, let line):
            return "line \(line): recursive shader chunk include '\(name)'"
        }
    }
}

/// Expands `#include <three:chunk>` directives, injects `#define` values, and prepends the MSL prelude.
@ThreeMemberwiseInit
struct ShaderAssembler: Sendable {
    @ThreeInit(default: MSLPrelude.chunks)
    var chunks: [String: String]
    @ThreeInit(default: MSLPrelude.source)
    var prelude: String

    /// Returns a complete MSL source string.
    ///
    /// The output starts with the prelude, followed by `#define` lines sorted by key, then the
    /// source with every `#include <three:chunk>` line replaced by the matching chunk text.
    func assemble(source: String, defines: [String: String] = [:]) throws -> String {
        let resolved = try resolve(source, chunkStack: [])
        var lines: [String] = []
        if !prelude.isEmpty {
            lines.append(prelude)
        }
        for key in defines.keys.sorted() {
            let value = defines[key] ?? ""
            lines.append(value.isEmpty ? "#define \(key)" : "#define \(key) \(value)")
        }
        lines.append(resolved)
        return lines.joined(separator: "\n")
    }

    private func resolve(_ source: String, chunkStack: [String]) throws -> String {
        let lines = source.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        var output: [String] = []
        output.reserveCapacity(lines.count)
        for (index, line) in lines.enumerated() {
            guard let name = Self.includeName(in: line) else {
                output.append(line)
                continue
            }
            guard let chunk = chunks[name] else {
                throw ShaderAssemblerError.missingChunk(name: name, line: index + 1)
            }
            guard !chunkStack.contains(name) else {
                throw ShaderAssemblerError.recursiveInclude(name: name, line: index + 1)
            }
            output.append(try resolve(chunk, chunkStack: chunkStack + [name]))
        }
        return output.joined(separator: "\n")
    }

    private static func includeName(in line: String) -> String? {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasPrefix("#include") else { return nil }
        let remainder = trimmed.dropFirst("#include".count).trimmingCharacters(in: .whitespaces)
        guard remainder.hasPrefix("<three:"),
            let close = remainder.firstIndex(of: ">")
        else {
            return nil
        }
        let start = remainder.index(remainder.startIndex, offsetBy: "<three:".count)
        let name = String(remainder[start..<close])
        return name.isEmpty ? nil : name
    }
}
