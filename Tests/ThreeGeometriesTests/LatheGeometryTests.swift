import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("LatheGeometry")
struct LatheGeometryTests {
    private func makeGeometries() -> [LatheGeometry] {
        [
            LatheGeometry([]),
            LatheGeometry(),
            LatheGeometry([Vector2(0, -0.5), Vector2(0.5, 0), Vector2(0, 0.5)], 16),
            LatheGeometry([Vector2(0, -0.5), Vector2(0.5, 0), Vector2(0, 0.5)], 8, 0, .pi),
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((LatheGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(LatheGeometry().type == "LatheGeometry")
    }

    @Test("type")
    func type() {
        #expect(LatheGeometry().type == "LatheGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("normals")
    func normals() {
        let normals = LatheGeometry().getAttribute("normal")!
        var nonUnitNormals = 0

        for i in 0..<normals.count {
            let x = normals.getX(i)
            let y = normals.getY(i)
            let z = normals.getZ(i)
            if abs(sqrt(x * x + y * y + z * z) - 1) > 1e-6 {
                nonUnitNormals += 1
            }
        }

        #expect(nonUnitNormals == 0)
    }

    @Test("attributes and bounds")
    func attributesAndBounds() {
        let geometry = LatheGeometry()
        #expect(geometry.isLatheGeometry)
        #expect(geometry.parameters == LatheGeometry.Parameters())
        #expect(geometry.getAttribute("position")?.count == 13 * 3)
        #expect(geometry.getAttribute("uv")?.count == 13 * 3)
        #expect(geometry.getAttribute("normal")?.count == 13 * 3)
        #expect(geometry.getIndex()?.count == 12 * 2 * 6)

        geometry.computeBoundingBox()
        expectClose(geometry.boundingBox!.min, Vector3(-0.5, -0.5, -0.5), tolerance: 0.001)
        expectClose(geometry.boundingBox!.max, Vector3(0.5, 0.5, 0.5), tolerance: 0.001)
    }

    @Test("partial lathe")
    func partialLathe() {
        let full = LatheGeometry([Vector2(0, -1), Vector2(1, 0), Vector2(0, 1)], 8, 0, .pi * 2)
        let half = LatheGeometry([Vector2(0, -1), Vector2(1, 0), Vector2(0, 1)], 4, 0, .pi)
        #expect(full.getAttribute("position")?.count == 9 * 3)
        #expect(half.getAttribute("position")?.count == 5 * 3)
        #expect(half.getAttribute("uv")!.array.toArray().prefix(6).map { $0 } == [0, 0, 0, 0.5, 0, 1])
        #expect(half.getAttribute("uv")!.array.toArray().suffix(6).map { $0 } == [1, 0, 1, 0.5, 1, 1])
    }
}
