import CoreGraphics
import Testing
import ThreeMath

@testable import ThreeCurves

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

func expectClose(_ actual: [CGFloat], _ expected: [CGFloat], tolerance: CGFloat = 1e-5) {
    #expect(actual.count == expected.count)
    for i in 0..<min(actual.count, expected.count) {
        expectClose(actual[i], expected[i], tolerance: tolerance)
    }
}

func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
    expectClose(CGFloat(actual), CGFloat(expected), tolerance: CGFloat(tolerance))
}
