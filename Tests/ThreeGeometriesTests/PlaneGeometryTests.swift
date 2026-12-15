import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("PlaneGeometry")
struct PlaneGeometryTests {
    private func makeGeometries() -> [PlaneGeometry] {
        [
            PlaneGeometry(),
            PlaneGeometry(10),
            PlaneGeometry(10, 30),
            PlaneGeometry(10, 30, 3),
            PlaneGeometry(10, 30, 3, 5),
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((PlaneGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(PlaneGeometry().type == "PlaneGeometry")
    }

    @Test("type")
    func type() {
        #expect(PlaneGeometry().type == "PlaneGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("attributes and bounds")
    func attributesAndBounds() {
        let geometry = PlaneGeometry()
        #expect(geometry.isPlaneGeometry)
        #expect(
            geometry.parameters == PlaneGeometry.Parameters(width: 1, height: 1, widthSegments: 1, heightSegments: 1)
        )
        #expect(geometry.getAttribute("position")?.count == 4)
        #expect(geometry.getIndex()?.count == 6)
        #expect(geometry.groups.isEmpty)
        #expect(geometry.getAttribute("normal")!.array.toArray() == [0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1])
        #expect(geometry.getAttribute("uv")!.array.toArray() == [0, 1, 1, 1, 0, 0, 1, 0])

        geometry.computeBoundingBox()
        #expect(geometry.boundingBox?.min == Vector3(-0.5, -0.5, 0))
        #expect(geometry.boundingBox?.max == Vector3(0.5, 0.5, 0))

        let segmented = PlaneGeometry(10, 30, 3, 5)
        #expect(segmented.getAttribute("position")?.count == 4 * 6)
        #expect(segmented.getIndex()?.count == 3 * 5 * 6)
    }
}
