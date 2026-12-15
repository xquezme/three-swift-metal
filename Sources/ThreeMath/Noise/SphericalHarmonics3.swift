import CoreGraphics
import Foundation

/// A third-order spherical harmonics expansion used for light probes.
///
/// ```js
/// const sh = new THREE.SphericalHarmonics3();
/// sh.coefficients[ 0 ].set( 1, 0, 0 );
/// const radiance = sh.getAt( new THREE.Vector3( 0, 1, 0 ), new THREE.Vector3() );
/// ```
///
/// ```swift
/// var sh = SphericalHarmonics3()
/// sh.coefficients[0].set(1, 0, 0)
/// var radiance = Vector3()
/// sh.getAt(Vector3(0, 1, 0), &radiance)
/// ```
public struct SphericalHarmonics3: Sendable, Equatable, Hashable {
    /// The type flag corresponding to Three.js `isSphericalHarmonics3`.
    public var isSphericalHarmonics3: Bool { true }

    /// The nine SH coefficients.
    public var coefficients: [Vector3]

    public init() {
        coefficients = Array(repeating: Vector3(), count: 9)
    }

    @discardableResult
    public mutating func set(_ coefficients: [Vector3]) -> Self {
        for i in 0..<9 {
            self.coefficients[i].copy(coefficients[i])
        }
        return self
    }

    @discardableResult
    public mutating func zero() -> Self {
        for i in 0..<9 {
            coefficients[i].set(0, 0, 0)
        }
        return self
    }

    @discardableResult
    public func getAt(_ normal: Vector3, _ target: inout Vector3) -> Vector3 {
        let x = normal.x
        let y = normal.y
        let z = normal.z

        target.copy(coefficients[0])
        target.multiplyScalar(0.282095)

        target.addScaledVector(coefficients[1], 0.488603 * y)
        target.addScaledVector(coefficients[2], 0.488603 * z)
        target.addScaledVector(coefficients[3], 0.488603 * x)

        target.addScaledVector(coefficients[4], 1.092548 * (x * y))
        target.addScaledVector(coefficients[5], 1.092548 * (y * z))
        target.addScaledVector(coefficients[6], 0.315392 * (3.0 * z * z - 1.0))
        target.addScaledVector(coefficients[7], 1.092548 * (x * z))
        target.addScaledVector(coefficients[8], 0.546274 * (x * x - y * y))

        return target
    }

    @discardableResult
    public func getIrradianceAt(_ normal: Vector3, _ target: inout Vector3) -> Vector3 {
        let x = normal.x
        let y = normal.y
        let z = normal.z

        target.copy(coefficients[0])
        target.multiplyScalar(0.886227)

        target.addScaledVector(coefficients[1], 2.0 * 0.511664 * y)
        target.addScaledVector(coefficients[2], 2.0 * 0.511664 * z)
        target.addScaledVector(coefficients[3], 2.0 * 0.511664 * x)

        target.addScaledVector(coefficients[4], 2.0 * 0.429043 * x * y)
        target.addScaledVector(coefficients[5], 2.0 * 0.429043 * y * z)
        target.addScaledVector(coefficients[6], 0.743125 * z * z - 0.247708)
        target.addScaledVector(coefficients[7], 2.0 * 0.429043 * x * z)
        target.addScaledVector(coefficients[8], 0.429043 * (x * x - y * y))

        return target
    }

    @discardableResult
    public mutating func add(_ sh: SphericalHarmonics3) -> Self {
        for i in 0..<9 {
            coefficients[i].add(sh.coefficients[i])
        }
        return self
    }

    @discardableResult
    public mutating func addScaledSH(_ sh: SphericalHarmonics3, _ s: CGFloat) -> Self {
        for i in 0..<9 {
            coefficients[i].addScaledVector(sh.coefficients[i], s)
        }
        return self
    }

    @discardableResult
    public mutating func scale(_ s: CGFloat) -> Self {
        for i in 0..<9 {
            coefficients[i].multiplyScalar(s)
        }
        return self
    }

    @discardableResult
    public mutating func lerp(_ sh: SphericalHarmonics3, _ alpha: CGFloat) -> Self {
        for i in 0..<9 {
            coefficients[i].lerp(sh.coefficients[i], alpha)
        }
        return self
    }

    public func equals(_ sh: SphericalHarmonics3) -> Bool {
        for i in 0..<9 where !coefficients[i].equals(sh.coefficients[i]) {
            return false
        }
        return true
    }

    @discardableResult
    public mutating func copy(_ sh: SphericalHarmonics3) -> Self {
        set(sh.coefficients)
    }

    public func clone() -> SphericalHarmonics3 {
        var copy = SphericalHarmonics3()
        copy.copy(self)
        return copy
    }

    @discardableResult
    public mutating func fromArray(_ array: [CGFloat], _ offset: Int = 0) -> Self {
        for i in 0..<9 {
            coefficients[i].fromArray(array, offset + i * 3)
        }
        return self
    }

    @discardableResult
    public func toArray(_ array: inout [CGFloat], _ offset: Int = 0) -> [CGFloat] {
        for i in 0..<9 {
            _ = coefficients[i].toArray(&array, offset + i * 3)
        }
        return array
    }

    public func toArray() -> [CGFloat] {
        var array: [CGFloat] = []
        return toArray(&array)
    }

    public static func getBasisAt(_ normal: Vector3, _ shBasis: inout [CGFloat]) {
        let x = normal.x
        let y = normal.y
        let z = normal.z

        shBasis.ensureSize(9)

        shBasis[0] = 0.282095
        shBasis[1] = 0.488603 * y
        shBasis[2] = 0.488603 * z
        shBasis[3] = 0.488603 * x
        shBasis[4] = 1.092548 * x * y
        shBasis[5] = 1.092548 * y * z
        shBasis[6] = 0.315392 * (3 * z * z - 1)
        shBasis[7] = 1.092548 * x * z
        shBasis[8] = 0.546274 * (x * x - y * y)
    }
}
