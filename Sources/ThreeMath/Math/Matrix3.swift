import CoreGraphics
import Foundation
import simd

/// A 3x3 matrix.
///
/// Arguments to the initializer and `set(_:_:_:_:_:_:_:_:_:)` are in row-major order, while `elements` is stored in column-major order.
///
/// ```js
/// const m = new THREE.Matrix3();
/// m.set( 11, 12, 13,
///        21, 22, 23,
///        31, 32, 33 );
/// const elements = m.elements;
/// ```
///
/// ```swift
/// var m = Matrix3()
/// m.set(11, 12, 13,
///       21, 22, 23,
///       31, 32, 33)
/// let elements = m.elements
/// ```
public struct Matrix3: Sendable, Equatable, Hashable {
    /// The type flag corresponding to Three.js `isMatrix3`.
    public var isMatrix3: Bool { true }

    private var storage: simd_double3x3

    /// The column-major matrix elements.
    public var elements: [CGFloat] {
        get {
            let columns = storage.columns
            return [
                columns.0.x, columns.0.y, columns.0.z,
                columns.1.x, columns.1.y, columns.1.z,
                columns.2.x, columns.2.y, columns.2.z,
            ]
        }
        set {
            storage = simd_double3x3(
                columns: (
                    SIMD3<Double>(newValue[0], newValue[1], newValue[2]),
                    SIMD3<Double>(newValue[3], newValue[4], newValue[5]),
                    SIMD3<Double>(newValue[6], newValue[7], newValue[8]),
                )
            )
        }
    }

    public init() {
        storage = simd_double3x3(
            columns: (
                SIMD3<Double>(1, 0, 0),
                SIMD3<Double>(0, 1, 0),
                SIMD3<Double>(0, 0, 1),
            )
        )
    }

    public init(
        _ n11: CGFloat,
        _ n12: CGFloat,
        _ n13: CGFloat,
        _ n21: CGFloat,
        _ n22: CGFloat,
        _ n23: CGFloat,
        _ n31: CGFloat,
        _ n32: CGFloat,
        _ n33: CGFloat,
    ) {
        storage = simd_double3x3(
            columns: (
                SIMD3<Double>(1, 0, 0),
                SIMD3<Double>(0, 1, 0),
                SIMD3<Double>(0, 0, 1),
            )
        )
        set(n11, n12, n13, n21, n22, n23, n31, n32, n33)
    }

    /// Sets the matrix elements, given in row-major order.
    @discardableResult
    public mutating func set(
        _ n11: CGFloat,
        _ n12: CGFloat,
        _ n13: CGFloat,
        _ n21: CGFloat,
        _ n22: CGFloat,
        _ n23: CGFloat,
        _ n31: CGFloat,
        _ n32: CGFloat,
        _ n33: CGFloat,
    ) -> Self {
        storage = simd_double3x3(
            columns: (
                SIMD3<Double>(n11, n21, n31),
                SIMD3<Double>(n12, n22, n32),
                SIMD3<Double>(n13, n23, n33),
            )
        )
        return self
    }

    @discardableResult
    public mutating func identity() -> Self {
        set(
            1,
            0,
            0,
            0,
            1,
            0,
            0,
            0,
            1,
        )
    }

    @discardableResult
    public mutating func copy(_ m: Matrix3) -> Self {
        storage = m.storage
        return self
    }

    @discardableResult
    public mutating func extractBasis(_ xAxis: inout Vector3, _ yAxis: inout Vector3, _ zAxis: inout Vector3) -> Self {
        xAxis.setFromMatrix3Column(self, 0)
        yAxis.setFromMatrix3Column(self, 1)
        zAxis.setFromMatrix3Column(self, 2)
        return self
    }

    @discardableResult
    public mutating func setFromMatrix4(_ m: Matrix4) -> Self {
        let me = m.elements
        return set(
            me[0],
            me[4],
            me[8],
            me[1],
            me[5],
            me[9],
            me[2],
            me[6],
            me[10],
        )
    }

    @discardableResult
    public mutating func multiply(_ m: Matrix3) -> Self {
        multiplyMatrices(self, m)
    }

    @discardableResult
    public mutating func premultiply(_ m: Matrix3) -> Self {
        multiplyMatrices(m, self)
    }

    @discardableResult
    public mutating func multiplyMatrices(_ a: Matrix3, _ b: Matrix3) -> Self {
        let ae = a.elements
        let be = b.elements

        let a11 = ae[0]
        let a12 = ae[3]
        let a13 = ae[6]
        let a21 = ae[1]
        let a22 = ae[4]
        let a23 = ae[7]
        let a31 = ae[2]
        let a32 = ae[5]
        let a33 = ae[8]

        let b11 = be[0]
        let b12 = be[3]
        let b13 = be[6]
        let b21 = be[1]
        let b22 = be[4]
        let b23 = be[7]
        let b31 = be[2]
        let b32 = be[5]
        let b33 = be[8]

        elements = [
            a11 * b11 + a12 * b21 + a13 * b31,
            a21 * b11 + a22 * b21 + a23 * b31,
            a31 * b11 + a32 * b21 + a33 * b31,

            a11 * b12 + a12 * b22 + a13 * b32,
            a21 * b12 + a22 * b22 + a23 * b32,
            a31 * b12 + a32 * b22 + a33 * b32,

            a11 * b13 + a12 * b23 + a13 * b33,
            a21 * b13 + a22 * b23 + a23 * b33,
            a31 * b13 + a32 * b23 + a33 * b33,
        ]
        return self
    }

    @discardableResult
    public mutating func multiplyScalar(_ s: CGFloat) -> Self {
        elements = elements.map { $0 * s }
        return self
    }

    public func determinant() -> CGFloat {
        let te = elements
        let a = te[0]
        let b = te[1]
        let c = te[2]
        let d = te[3]
        let e = te[4]
        let f = te[5]
        let g = te[6]
        let h = te[7]
        let i = te[8]

        return a * e * i - a * f * h - b * d * i + b * f * g + c * d * h - c * e * g
    }

    @discardableResult
    public mutating func invert() -> Self {
        let te = elements

        let n11 = te[0]
        let n21 = te[1]
        let n31 = te[2]
        let n12 = te[3]
        let n22 = te[4]
        let n32 = te[5]
        let n13 = te[6]
        let n23 = te[7]
        let n33 = te[8]

        let t11 = n33 * n22 - n32 * n23
        let t12 = n32 * n13 - n33 * n12
        let t13 = n23 * n12 - n22 * n13

        let det = n11 * t11 + n21 * t12 + n31 * t13

        if det == 0 { return set(0, 0, 0, 0, 0, 0, 0, 0, 0) }

        let detInv = 1 / det

        elements = [
            t11 * detInv,
            (n31 * n23 - n33 * n21) * detInv,
            (n32 * n21 - n31 * n22) * detInv,

            t12 * detInv,
            (n33 * n11 - n31 * n13) * detInv,
            (n31 * n12 - n32 * n11) * detInv,

            t13 * detInv,
            (n21 * n13 - n23 * n11) * detInv,
            (n22 * n11 - n21 * n12) * detInv,
        ]
        return self
    }

    @discardableResult
    public mutating func transpose() -> Self {
        var m = elements
        m.swapAt(1, 3)
        m.swapAt(2, 6)
        m.swapAt(5, 7)
        elements = m
        return self
    }

    @discardableResult
    public mutating func getNormalMatrix(_ matrix4: Matrix4) -> Self {
        setFromMatrix4(matrix4)
        invert()
        return transpose()
    }

    @discardableResult
    public mutating func transposeIntoArray(_ r: inout [CGFloat]) -> Self {
        let m = elements
        r.ensureSize(9)
        r[0] = m[0]
        r[1] = m[3]
        r[2] = m[6]
        r[3] = m[1]
        r[4] = m[4]
        r[5] = m[7]
        r[6] = m[2]
        r[7] = m[5]
        r[8] = m[8]
        return self
    }

    @discardableResult
    public mutating func setUvTransform(
        _ tx: CGFloat,
        _ ty: CGFloat,
        _ sx: CGFloat,
        _ sy: CGFloat,
        _ rotation: CGFloat,
        _ cx: CGFloat,
        _ cy: CGFloat,
    ) -> Self {
        let c = cos(rotation)
        let s = sin(rotation)

        return set(
            sx * c,
            sx * s,
            -sx * (c * cx + s * cy) + cx + tx,
            -sy * s,
            sy * c,
            -sy * (-s * cx + c * cy) + cy + ty,
            0,
            0,
            1,
        )
    }

    @available(*, deprecated, message: "Use makeScale(_:_:) instead.")
    @discardableResult
    public mutating func scale(_ sx: CGFloat, _ sy: CGFloat) -> Self {
        var m = Matrix3()
        m.makeScale(sx, sy)
        return premultiply(m)
    }

    @available(*, deprecated, message: "Use makeRotation(_:) instead.")
    @discardableResult
    public mutating func rotate(_ theta: CGFloat) -> Self {
        var m = Matrix3()
        m.makeRotation(-theta)
        return premultiply(m)
    }

    @available(*, deprecated, message: "Use makeTranslation(_:_:) instead.")
    @discardableResult
    public mutating func translate(_ tx: CGFloat, _ ty: CGFloat) -> Self {
        var m = Matrix3()
        m.makeTranslation(tx, ty)
        return premultiply(m)
    }

    @discardableResult
    public mutating func makeTranslation(_ x: CGFloat, _ y: CGFloat) -> Self {
        set(
            1,
            0,
            x,
            0,
            1,
            y,
            0,
            0,
            1,
        )
    }

    @discardableResult
    public mutating func makeTranslation(_ v: Vector2) -> Self {
        makeTranslation(v.x, v.y)
    }

    @discardableResult
    public mutating func makeRotation(_ theta: CGFloat) -> Self {
        let c = cos(theta)
        let s = sin(theta)

        return set(
            c,
            -s,
            0,
            s,
            c,
            0,
            0,
            0,
            1,
        )
    }

    @discardableResult
    public mutating func makeScale(_ x: CGFloat, _ y: CGFloat) -> Self {
        set(
            x,
            0,
            0,
            0,
            y,
            0,
            0,
            0,
            1,
        )
    }

    public func equals(_ matrix: Matrix3) -> Bool {
        elements == matrix.elements
    }

    @discardableResult
    public mutating func fromArray(_ array: [CGFloat], _ offset: Int = 0) -> Self {
        var te = elements
        for i in 0..<9 {
            te[i] = array[i + offset]
        }
        elements = te
        return self
    }

    @discardableResult
    public func toArray(_ array: inout [CGFloat], _ offset: Int = 0) -> [CGFloat] {
        let te = elements
        array.ensureSize(offset + 9)
        for i in 0..<9 {
            array[offset + i] = te[i]
        }
        return array
    }

    public func toArray() -> [CGFloat] {
        var array: [CGFloat] = []
        return toArray(&array)
    }

    public func clone() -> Matrix3 {
        var result = Matrix3()
        result.fromArray(elements)
        return result
    }

    public static func == (lhs: Matrix3, rhs: Matrix3) -> Bool {
        lhs.elements == rhs.elements
    }

    public func hash(into hasher: inout Hasher) {
        for element in elements {
            hasher.combine(element)
        }
    }
}
