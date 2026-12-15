import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("PolyhedronGeometry")
struct PolyhedronGeometryTests {
    private func makeGeometries() -> [PolyhedronGeometry] {
        let vertices: [CGFloat] = [
            1, 1, 1, -1, -1, 1, -1, 1, -1, 1, -1, -1,
        ]
        let indices: [Int] = [
            2, 1, 0, 0, 3, 2, 1, 3, 0, 2, 3, 1,
        ]
        return [
            PolyhedronGeometry(vertices, indices)
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((PolyhedronGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(PolyhedronGeometry().type == "PolyhedronGeometry")
    }

    @Test("type")
    func type() {
        #expect(PolyhedronGeometry().type == "PolyhedronGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("attributes and bounds")
    func attributesAndBounds() {
        let vertices: [CGFloat] = [
            1, 1, 1, -1, -1, 1, -1, 1, -1, 1, -1, -1,
        ]
        let indices: [Int] = [
            2, 1, 0, 0, 3, 2, 1, 3, 0, 2, 3, 1,
        ]
        let geometry = PolyhedronGeometry(vertices, indices)
        #expect(geometry.isPolyhedronGeometry)
        #expect(
            geometry.parameters
                == PolyhedronGeometry.Parameters(
                    vertices: vertices,
                    indices: indices,
                    radius: 1,
                    detail: 0,
                )
        )
        #expect(geometry.getIndex() == nil)
        #expect(geometry.getAttribute("position")?.count == 12)
        #expect(geometry.getAttribute("normal")?.count == 12)
        #expect(geometry.getAttribute("uv")?.count == 12)
        #expect(geometry.groups.isEmpty)

        geometry.computeBoundingSphere()
        expectClose(geometry.boundingSphere!.radius, 1, tolerance: 0.001)

        let subdivided = PolyhedronGeometry(vertices, indices, 2, 1)
        #expect(subdivided.getAttribute("position")?.count == 16 * 3)
        subdivided.computeBoundingSphere()
        expectClose(subdivided.boundingSphere!.radius, 2, tolerance: 0.001)

        let radius2 = PolyhedronGeometry(vertices, indices, 2)
        radius2.computeBoundingBox()
        expectClose(radius2.boundingBox!.max.x, 2 / sqrt(CGFloat(3)), tolerance: 0.001)
    }
}
