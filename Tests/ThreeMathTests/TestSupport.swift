import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

let x: CGFloat = 2
let y: CGFloat = 3
let z: CGFloat = 4
let w: CGFloat = 5
let eps: CGFloat = 0.0001

let negInf2 = Vector2(-CGFloat.infinity, -CGFloat.infinity)
let posInf2 = Vector2(CGFloat.infinity, CGFloat.infinity)
let negOne2 = Vector2(-1, -1)
let zero2 = Vector2()
let one2 = Vector2(1, 1)
let two2 = Vector2(2, 2)

let negInf3 = Vector3(-CGFloat.infinity, -CGFloat.infinity, -CGFloat.infinity)
let posInf3 = Vector3(CGFloat.infinity, CGFloat.infinity, CGFloat.infinity)
let zero3 = Vector3()
let one3 = Vector3(1, 1, 1)
let two3 = Vector3(2, 2, 2)

func expectClose(_ actual: CGFloat, _ expected: CGFloat, tolerance: CGFloat = 1e-5) {
    let limit = tolerance * max(1, abs(expected))
    #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
}

func expectClose(_ actual: Vector2, _ expected: Vector2, tolerance: CGFloat = 1e-5) {
    expectClose(actual.x, expected.x, tolerance: tolerance)
    expectClose(actual.y, expected.y, tolerance: tolerance)
}

func expectClose(_ actual: Vector3, _ expected: Vector3, tolerance: CGFloat = 1e-5) {
    expectClose(actual.x, expected.x, tolerance: tolerance)
    expectClose(actual.y, expected.y, tolerance: tolerance)
    expectClose(actual.z, expected.z, tolerance: tolerance)
}

func expectClose(_ actual: Vector4, _ expected: Vector4, tolerance: CGFloat = 1e-5) {
    expectClose(actual.x, expected.x, tolerance: tolerance)
    expectClose(actual.y, expected.y, tolerance: tolerance)
    expectClose(actual.z, expected.z, tolerance: tolerance)
    expectClose(actual.w, expected.w, tolerance: tolerance)
}

func expectClose(_ actual: Quaternion, _ expected: Quaternion, tolerance: CGFloat = 1e-5) {
    expectClose(actual.x, expected.x, tolerance: tolerance)
    expectClose(actual.y, expected.y, tolerance: tolerance)
    expectClose(actual.z, expected.z, tolerance: tolerance)
    expectClose(actual.w, expected.w, tolerance: tolerance)
}

func expectMatrixClose(_ a: Matrix3, _ b: Matrix3, tolerance: CGFloat = 0.0001) {
    let ae = a.elements
    let be = b.elements
    #expect(ae.count == be.count)
    for i in 0..<min(ae.count, be.count) {
        expectClose(ae[i], be[i], tolerance: tolerance)
    }
}

func expectMatrixClose(_ a: Matrix4, _ b: Matrix4, tolerance: CGFloat = 0.0001) {
    let ae = a.elements
    let be = b.elements
    #expect(ae.count == be.count)
    for i in 0..<min(ae.count, be.count) {
        expectClose(ae[i], be[i], tolerance: tolerance)
    }
}

func expectElementsClose(_ a: [CGFloat], _ b: [CGFloat], tolerance: CGFloat = 0.0001) {
    #expect(a.count == b.count)
    for i in 0..<min(a.count, b.count) {
        expectClose(a[i], b[i], tolerance: tolerance)
    }
}

struct TestBufferAttribute: BufferAttributeReadable {
    let data: [CGFloat]
    let itemSize: Int

    init(_ data: [CGFloat], _ itemSize: Int) {
        self.data = data
        self.itemSize = itemSize
    }

    var count: Int {
        data.count / itemSize
    }

    func getX(_ index: Int) -> CGFloat {
        data[index * itemSize]
    }

    func getY(_ index: Int) -> CGFloat {
        itemSize > 1 ? data[index * itemSize + 1] : 0
    }

    func getZ(_ index: Int) -> CGFloat {
        itemSize > 2 ? data[index * itemSize + 2] : 0
    }

    func getW(_ index: Int) -> CGFloat {
        itemSize > 3 ? data[index * itemSize + 3] : 0
    }
}

struct TestPerspectiveCamera: CameraMatrixSource {
    let matrixWorldInverse: Matrix4
    let projectionMatrix: Matrix4
    let projectionMatrixInverse: Matrix4
    let matrixWorld: Matrix4

    init(_ fov: CGFloat, _ aspect: CGFloat, _ near: CGFloat, _ far: CGFloat) {
        let top = near * tan(MathUtils.degToRad(0.5 * fov))
        let height = 2 * top
        let width = aspect * height
        let left = -0.5 * width

        var projection = Matrix4()
        projection.makePerspective(left, left + width, top, top - height, near, far)
        projectionMatrix = projection

        var inverse = projection
        inverse.invert()
        projectionMatrixInverse = inverse

        matrixWorldInverse = Matrix4()
        matrixWorld = Matrix4()
    }
}

private let colorManagementTestLock = NSLock()

func withColorManagement(_ enabled: Bool, _ body: () -> Void) {
    colorManagementTestLock.lock()
    let previous = ColorManagement.enabled
    ColorManagement.enabled = enabled
    defer {
        ColorManagement.enabled = previous
        colorManagementTestLock.unlock()
    }
    body()
}

func expectThrows(_ messagePart: String, _ body: () throws -> Void) {
    var thrown = false
    do {
        try body()
    } catch {
        thrown = true
        #expect("\(error)".contains(messagePart))
    }
    #expect(thrown)
}

func withValue<T>(_ value: T, _ body: (inout T) -> Void) -> T {
    var copy = value
    body(&copy)
    return copy
}

func withColorManagementTestLock(_ body: () -> Void) {
    colorManagementTestLock.lock()
    defer { colorManagementTestLock.unlock() }
    body()
}

func compareBox(_ a: Box3, _ b: Box3, threshold: CGFloat = 0.0001) -> Bool {
    a.min.distanceTo(b.min) < threshold && a.max.distanceTo(b.max) < threshold
}

func comparePlane(_ a: Plane, _ b: Plane, threshold: CGFloat = 0.0001) -> Bool {
    a.normal.distanceTo(b.normal) < threshold && abs(a.constant - b.constant) < threshold
}

func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
    expectClose(CGFloat(actual), CGFloat(expected), tolerance: CGFloat(tolerance))
}
