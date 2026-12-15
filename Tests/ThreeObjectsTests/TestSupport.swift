import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

func translationMatrix(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Matrix4 {
    var matrix = Matrix4()
    matrix.makeTranslation(x, y, z)
    return matrix
}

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

func expectClose(_ actual: Quaternion, _ expected: Quaternion, tolerance: CGFloat = 1e-5) {
    expectClose(actual.x, expected.x, tolerance: tolerance)
    expectClose(actual.y, expected.y, tolerance: tolerance)
    expectClose(actual.z, expected.z, tolerance: tolerance)
    expectClose(actual.w, expected.w, tolerance: tolerance)
}

func expectMatrixClose(
    _ actual: Matrix4,
    _ expected: Matrix4,
    tolerance: CGFloat = 0.0001,
) {
    let a = actual.elements
    let e = expected.elements
    for index in 0..<16 {
        expectClose(a[index], e[index], tolerance: tolerance)
    }
}

func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
    expectClose(CGFloat(actual), CGFloat(expected), tolerance: CGFloat(tolerance))
}
