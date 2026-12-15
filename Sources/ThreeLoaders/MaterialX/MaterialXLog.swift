import Foundation
import ThreeCore
import ThreeMacros

/// Codes emitted by the MaterialX loader diagnostics log.
@ThreeMemberwiseInit
public struct MaterialXLogCode: Sendable, Equatable {
    public let name: String
    public let label: String
    public let severity: String
}

/// Standard MaterialX diagnostic codes.
public enum MaterialXLogCodes: Sendable {
    public static let unsupportedNode = MaterialXLogCode(
        name: "UNSUPPORTED_NODE",
        label: "unsupported-node",
        severity: "error",
    )
    public static let ignoredSurfaceInput = MaterialXLogCode(
        name: "IGNORED_SURFACE_INPUT",
        label: "ignored-surface-input",
        severity: "warning",
    )
    public static let missingReference = MaterialXLogCode(
        name: "MISSING_REFERENCE",
        label: "missing-reference",
        severity: "error",
    )
    public static let missingMaterial = MaterialXLogCode(
        name: "MISSING_MATERIAL",
        label: "missing-material",
        severity: "error",
    )
    public static let invalidValue = MaterialXLogCode(name: "INVALID_VALUE", label: "invalid-value", severity: "error")
    public static let textureLoadFailed = MaterialXLogCode(
        name: "TEXTURE_LOAD_FAILED",
        label: "texture-load-failed",
        severity: "warning",
    )
    public static let unknownInput = MaterialXLogCode(name: "UNKNOWN_INPUT", label: "unknown-input", severity: "error")
    public static let invalidOutputConnection = MaterialXLogCode(
        name: "INVALID_OUTPUT_CONNECTION",
        label: "invalid-output-connection",
        severity: "error",
    )
    public static let typeMismatch = MaterialXLogCode(name: "TYPE_MISMATCH", label: "type-mismatch", severity: "error")
}

/// Diagnostic entry collected by `MaterialXLog`.
public struct MaterialXLogEntry: Sendable, Equatable {
    public let code: String
    public let severity: String
    public let message: String
    public let nodeName: String?
}

/// Collects MaterialX loader diagnostics.
///
/// ```js
/// const log = new MaterialXLog();
/// log.add( MaterialXLogCodes.MISSING_MATERIAL, 'Missing material' );
/// ```
///
/// ```swift
/// let log = MaterialXLog()
/// log.add(MaterialXLogCodes.missingMaterial, "Missing material")
/// ```
@MainActor
public final class MaterialXLog {
    public private(set) var entries: [MaterialXLogEntry] = []

    public init() {}

    public var errors: [MaterialXLogEntry] { entries.filter { $0.severity == "error" } }
    public var warnings: [MaterialXLogEntry] { entries.filter { $0.severity == "warning" } }

    /// Appends a diagnostic entry for the given code.
    public func add(_ code: MaterialXLogCode, message: String, nodeName: String? = nil) {
        entries.append(
            MaterialXLogEntry(code: code.label, severity: code.severity, message: message, nodeName: nodeName)
        )
    }

    /// Appends a diagnostic entry by named code.
    public func add(codeName: String, message: String, nodeName: String? = nil) {
        let code: MaterialXLogCode
        switch codeName {
        case "UNSUPPORTED_NODE": code = MaterialXLogCodes.unsupportedNode
        case "IGNORED_SURFACE_INPUT": code = MaterialXLogCodes.ignoredSurfaceInput
        case "MISSING_REFERENCE": code = MaterialXLogCodes.missingReference
        case "MISSING_MATERIAL": code = MaterialXLogCodes.missingMaterial
        case "INVALID_VALUE": code = MaterialXLogCodes.invalidValue
        case "TEXTURE_LOAD_FAILED": code = MaterialXLogCodes.textureLoadFailed
        case "UNKNOWN_INPUT": code = MaterialXLogCodes.unknownInput
        case "INVALID_OUTPUT_CONNECTION": code = MaterialXLogCodes.invalidOutputConnection
        case "TYPE_MISMATCH": code = MaterialXLogCodes.typeMismatch
        default: code = MaterialXLogCode(name: codeName, label: codeName, severity: "error")
        }
        add(code, message: message, nodeName: nodeName)
    }
}
