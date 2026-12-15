import Foundation
import ThreeMath

/// A value that can be cloned when a `Uniform` is cloned.
///
/// ```js
/// const uniform = new THREE.Uniform( new THREE.Vector3( 1, 2, 3 ) );
/// const copy = uniform.clone();
/// ```
///
/// ```swift
/// let uniform = Uniform(Vector3(1, 2, 3))
/// let copy = uniform.clone()
/// ```
public protocol UniformValue {
    func cloneUniformValue() -> Any
}

extension Vector2: UniformValue {
    public func cloneUniformValue() -> Any { clone() }
}

extension Vector3: UniformValue {
    public func cloneUniformValue() -> Any { clone() }
}

extension Vector4: UniformValue {
    public func cloneUniformValue() -> Any { clone() }
}

extension Matrix2: UniformValue {
    public func cloneUniformValue() -> Any {
        var copy = Matrix2()
        copy.fromArray(elements)
        return copy
    }
}

extension Matrix3: UniformValue {
    public func cloneUniformValue() -> Any { clone() }
}

extension Matrix4: UniformValue {
    public func cloneUniformValue() -> Any { clone() }
}

extension Euler: UniformValue {
    public func cloneUniformValue() -> Any { clone() }
}

extension Quaternion: UniformValue {
    public func cloneUniformValue() -> Any { clone() }
}

extension Color: UniformValue {
    public func cloneUniformValue() -> Any { clone() }
}

extension Spherical: UniformValue {
    public func cloneUniformValue() -> Any { clone() }
}

extension Cylindrical: UniformValue {
    public func cloneUniformValue() -> Any { clone() }
}

/// A global shader uniform value.
///
/// ```js
/// uniforms: {
///   time: { value: 1.0 },
///   resolution: new THREE.Uniform( new THREE.Vector2() )
/// };
/// ```
///
/// ```swift
/// let uniforms: [Uniform] = [
///     Uniform(1.0),
///     Uniform(Vector2())
/// ]
/// ```
@MainActor
public final class Uniform {
    /// The uniform value.
    public var value: Any

    public init(_ value: Any) {
        self.value = value
    }

    /// Returns a new uniform with copied values from this instance.
    public func clone() -> Uniform {
        if let cloneable = value as? UniformValue {
            return Uniform(cloneable.cloneUniformValue())
        }
        return Uniform(value)
    }
}
