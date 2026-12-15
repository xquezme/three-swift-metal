import CoreGraphics
import Testing
import ThreeNodes

/// Tests TSL node construction, operators, and type checks.
@MainActor
@Suite("TSLCore")
struct TSLCoreTests {
    @Test("Scalar constant independence")
    func scalarConstantIndependence() {
        let values = [0, 1, 2, 3, -1, -2]
        for value in values {
            let firstFloat = float(value)
            let secondFloat = float(value)
            #expect(firstFloat !== secondFloat)
            #expect(firstFloat.value as? CGFloat == CGFloat(value))
            #expect(secondFloat.value as? CGFloat == CGFloat(value))
            #expect(!firstFloat.isWeak)
            #expect(firstFloat.assignable)

            let firstInt = int(value)
            let secondInt = int(value)
            #expect(firstInt !== secondInt)
            #expect(firstInt.value as? Int == value)
            #expect(secondInt.value as? Int == value)
            #expect(!firstInt.isWeak)
            #expect(firstInt.assignable)
        }
    }

    @Test("Assignable shared constants")
    func assignableSharedConstants() {
        let shared = nodeObject(1)
        let first = nodeObjectAssignable(1)
        let second = nodeObjectAssignable(shared)

        #expect(nodeObject(1) === shared)
        #expect(first !== shared)
        #expect(second !== shared)
        #expect(first !== second)
        #expect(!shared.assignable)
        #expect(first.assignable)
        #expect(second.assignable)
        #expect(first.isWeak == shared.isWeak)
        #expect(first.toAssignable() === first)
        #expect(nodeObjectAssignable(first) === first)
    }
}
