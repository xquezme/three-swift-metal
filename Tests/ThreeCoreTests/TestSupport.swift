import CoreGraphics
import Foundation
import Testing
import ThreeMath

@testable import ThreeCore

let x: CGFloat = 2
let y: CGFloat = 3
let z: CGFloat = 4
let w: CGFloat = 5
let eps: CGFloat = 0.0001
let RadToDeg: CGFloat = 180 / .pi

func expectClose(_ actual: CGFloat, _ expected: CGFloat, tolerance: CGFloat = 1e-5) {
    let limit = tolerance * max(1, abs(expected))
    #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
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

func expectElementsClose(_ actual: [CGFloat], _ expected: [CGFloat], tolerance: CGFloat = 0.001) {
    #expect(actual.count == expected.count)
    for index in 0..<min(actual.count, expected.count) {
        expectClose(actual[index], expected[index], tolerance: tolerance)
    }
}

func matrixEquals4(_ a: Matrix4, _ b: Matrix4, tolerance: CGFloat = eps) -> Bool {
    let ae = a.elements
    let be = b.elements
    for index in 0..<16 where abs(ae[index] - be[index]) >= tolerance {
        return false
    }
    return true
}

func eulerEquals(_ a: Euler, _ b: Euler, tolerance: CGFloat = 0.0001) -> Bool {
    guard a.order == b.order else { return false }
    return abs(a.x - b.x) <= tolerance
        && abs(a.y - b.y) <= tolerance
        && abs(a.z - b.z) <= tolerance
}

func canonicalJSON(_ value: [String: Any]) -> String? {
    guard JSONSerialization.isValidJSONObject(value),
        let data = try? JSONSerialization.data(withJSONObject: value, options: [.sortedKeys])
    else { return nil }
    return String(data: data, encoding: .utf8)
}

func withValue<T>(_ value: T, _ body: (inout T) -> Void) -> T {
    var copy = value
    body(&copy)
    return copy
}

func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
    expectClose(CGFloat(actual), CGFloat(expected), tolerance: CGFloat(tolerance))
}
