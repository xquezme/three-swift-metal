import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// Utility helpers shared by MaterialX node translation.
///
/// ```js
/// normalizeSpaceName( ' WORLD ' );
/// ```
///
/// ```swift
/// MaterialXUtils.normalizeSpaceName(" WORLD ")
/// ```
public enum MaterialXUtils: Sendable {
    /// Texture wrapping modes keyed by MaterialX address mode name.
    public static let TEXTURE_ADDRESS_MODE_WRAPPING: [String: TextureWrapping] = [
        "constant": ClampToEdgeWrapping,
        "clamp": ClampToEdgeWrapping,
        "periodic": RepeatWrapping,
        "mirror": MirroredRepeatWrapping,
    ]

    private static let booleanOperators: Set<String> = ["&&", "||", "^^", "!", "==", "!=", "<", ">", "<=", ">="]

    /// Normalizes a MaterialX space name to `world` or `object`.
    public static func normalizeSpaceName(_ value: String?, fallback: String = "world") -> String {
        guard let value else { return fallback }
        let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if normalized.isEmpty { return fallback }
        if normalized == "world" { return "world" }
        if normalized == "object" || normalized == "model" { return "object" }
        return fallback
    }

    /// Returns whether a node type or operator produces a boolean value.
    public static func isBooleanNode(_ nodeType: String?, isOperatorNode: Bool = false, op: String = "") -> Bool {
        if nodeType == "bool" { return true }
        return isOperatorNode && booleanOperators.contains(op)
    }

    /// Converts a value to a boolean using MaterialX node semantics.
    public static func toBooleanNode(_ value: CGFloat?) -> Bool {
        guard let value else { return false }
        return value != 0
    }

    /// Returns the component count for a MaterialX type name.
    public static func getComponentCountForType(_ type: String) -> Int {
        switch type {
        case "vector2": return 2
        case "vector3", "color3": return 3
        default: return 4
        }
    }

    /// Returns the first three channels of a vector input.
    public static func toVec3Channels(_ input: Vector4) -> Vector3 {
        Vector3(input.x, input.y, input.z)
    }

    /// Normalizes a raw texture address mode attribute, defaulting to `periodic`.
    public static func resolveTextureAddressMode(_ value: String?) -> String? {
        guard let value else { return "periodic" }
        if value.isEmpty { return "periodic" }
        let mode = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return TEXTURE_ADDRESS_MODE_WRAPPING[mode] != nil ? mode : nil
    }
}
