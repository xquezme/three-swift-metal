import CoreGraphics
import simd

/// A 2x2 matrix.
///
/// Arguments to the initializer and `set(_:_:_:_:)` are in row-major order, while `elements` is stored in column-major order.
///
/// ```js
/// const m = new THREE.Matrix2();
/// m.set( 11, 12,
///        21, 22 );
/// const elements = m.elements;
/// ```
///
/// ```swift
/// var m = Matrix2()
/// m.set(11, 12,
///       21, 22)
/// let elements = m.elements
/// ```
public struct Matrix2: Sendable, Equatable, Hashable {
    /// The type flag corresponding to Three.js `isMatrix2`.
    public var isMatrix2: Bool { true }

    private var storage: simd_double2x2

    /// The column-major matrix elements.
    public var elements: [CGFloat] {
        get {
            let columns = storage.columns
            return [
                columns.0.x, columns.0.y,
                columns.1.x, columns.1.y,
            ]
        }
        set {
            storage = simd_double2x2(
                columns: (
                    SIMD2<Double>(newValue[0], newValue[1]),
                    SIMD2<Double>(newValue[2], newValue[3]),
                )
            )
        }
    }

    public init() {
        storage = simd_double2x2(
            columns: (
                SIMD2<Double>(1, 0),
                SIMD2<Double>(0, 1),
            )
        )
    }

    public init(_ n11: CGFloat, _ n12: CGFloat, _ n21: CGFloat, _ n22: CGFloat) {
        storage = simd_double2x2(
            columns: (
                SIMD2<Double>(1, 0),
                SIMD2<Double>(0, 1),
            )
        )
        set(n11, n12, n21, n22)
    }

    @discardableResult
    public mutating func identity() -> Self {
        set(
            1,
            0,
            0,
            1,
        )
    }

    @discardableResult
    public mutating func fromArray(_ array: [CGFloat], _ offset: Int = 0) -> Self {
        let te = [
            array[offset], array[offset + 1],
            array[offset + 2], array[offset + 3],
        ]
        elements = te
        return self
    }

    @discardableResult
    public mutating func set(_ n11: CGFloat, _ n12: CGFloat, _ n21: CGFloat, _ n22: CGFloat) -> Self {
        storage = simd_double2x2(
            columns: (
                SIMD2<Double>(n11, n21),
                SIMD2<Double>(n12, n22),
            )
        )
        return self
    }

    public static func == (lhs: Matrix2, rhs: Matrix2) -> Bool {
        lhs.elements == rhs.elements
    }

    public func hash(into hasher: inout Hasher) {
        for element in elements {
            hasher.combine(element)
        }
    }
}
