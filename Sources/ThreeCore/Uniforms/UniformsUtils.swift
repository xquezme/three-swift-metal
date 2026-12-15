import Foundation
import ThreeMath

/// Utilities for cloning and merging shader uniform definitions.
///
/// ```js
/// const merged = THREE.UniformsUtils.mergeUniforms( [ uniformsA, uniformsB ] );
/// ```
///
/// ```swift
/// let merged = UniformsUtils.mergeUniforms([["color": Uniform(Color(0xffffff))]])
/// ```
@MainActor
public enum UniformsUtils {
    /// Returns a deep copy of uniform definitions.
    public static func cloneUniforms(_ source: [String: Uniform]) -> [String: Uniform] {
        var result: [String: Uniform] = [:]
        for (name, uniform) in source {
            result[name] = cloneUniform(uniform)
        }
        return result
    }

    /// Merges uniform definitions into a single deep-copied dictionary.
    public static func mergeUniforms(_ groups: [[String: Uniform]]) -> [String: Uniform] {
        var merged: [String: Uniform] = [:]
        for group in groups {
            for (name, uniform) in cloneUniforms(group) {
                merged[name] = uniform
            }
        }
        return merged
    }

    /// Returns deep copies of a list of uniforms groups.
    public static func cloneUniformsGroups(_ source: [UniformsGroup]) -> [UniformsGroup] {
        source.map { $0.clone() }
    }

    private static func cloneUniform(_ uniform: Uniform) -> Uniform {
        if let array = uniform.value as? [Any] {
            return Uniform(array.map(cloneUniformValue))
        }
        return Uniform(cloneUniformValue(uniform.value))
    }

    private static func cloneUniformValue(_ value: Any) -> Any {
        if let cloneable = value as? UniformValue {
            return cloneable.cloneUniformValue()
        }
        return value
    }
}
