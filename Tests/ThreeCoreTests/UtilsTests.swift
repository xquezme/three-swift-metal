import CoreGraphics
import Foundation
import Testing
import ThreeMath

@testable import ThreeCore

@Suite("Core utils")
struct UtilsTests {
    @Test("arrayMin")
    func arrayMinValues() {
        #expect(arrayMin([] as [CGFloat]) == .infinity)
        #expect(arrayMin([5]) == 5)
        #expect(arrayMin([1, 5, 10]) == 1)
        #expect(arrayMin([5, 1, 10]) == 1)
        #expect(arrayMin([10, 5, 1]) == 1)
        #expect(arrayMin([-CGFloat.infinity, 0, CGFloat.infinity]) == -.infinity)
    }

    @Test("arrayMax")
    func arrayMaxValues() {
        #expect(arrayMax([] as [CGFloat]) == -.infinity)
        #expect(arrayMax([5]) == 5)
        #expect(arrayMax([10, 5, 1]) == 10)
        #expect(arrayMax([1, 10, 5]) == 10)
        #expect(arrayMax([1, 5, 10]) == 10)
        #expect(arrayMax([-0.0, 0.0]) == 0)
        #expect(arrayMax([-CGFloat.infinity, 0, CGFloat.infinity]) == .infinity)
    }

    @Test("getTypedArray")
    func getTypedArrayKinds() {
        let names: [(String, MathUtils.TypedArrayKind)] = [
            ("Int8Array", .int8),
            ("Uint8Array", .uint8),
            ("Uint8ClampedArray", .uint8Clamped),
            ("Int16Array", .int16),
            ("Uint16Array", .uint16),
            ("Int32Array", .int32),
            ("Uint32Array", .uint32),
            ("Float32Array", .float32),
            ("Float64Array", .float64),
        ]
        for (name, kind) in names {
            let array = getTypedArray(name, Data())
            #expect(array?.kind == kind)
            #expect(array?.length == 0)
        }
        #expect(getTypedArray("UnknownArray", Data()) == nil)
    }
}
