import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("TetrahedronGeometry")
struct TetrahedronGeometryTests {
    private func makeGeometries() -> [TetrahedronGeometry] {
        [
            TetrahedronGeometry(),
            TetrahedronGeometry(10),
            TetrahedronGeometry(10, 0),
        ]
    }

    @Test("Extending")
    func extending() {
        let object = TetrahedronGeometry()
        #expect((object as Any) is PolyhedronGeometry, "TetrahedronGeometry extends from PolyhedronGeometry")
    }

    @Test("Instancing")
    func instancing() {
        #expect(TetrahedronGeometry().type == "TetrahedronGeometry")
    }

    @Test("type")
    func type() {
        #expect(
            TetrahedronGeometry().type == "TetrahedronGeometry",
            "TetrahedronGeometry.type should be TetrahedronGeometry",
        )
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("attributes and bounds")
    func attributesAndBounds() {
        let geometry = TetrahedronGeometry()
        #expect(geometry.isTetrahedronGeometry)
        #expect(geometry.isPolyhedronGeometry)
        #expect(geometry.parameters.radius == 1)
        #expect(geometry.parameters.detail == 0)
        #expect(geometry.getAttribute("position")?.count == 12)
        #expect(geometry.getIndex() == nil)

        let detailed = TetrahedronGeometry(1, 1)
        #expect(detailed.getAttribute("position")?.count == 48)
        let json = detailed.toJSON()
        #expect(json["type"] as? String == "TetrahedronGeometry")
        #expect(json["radius"] as? CGFloat == 1)
        #expect(json["detail"] as? Int == 1)
        #expect(json["vertices"] == nil)

        geometry.computeBoundingSphere()
        expectClose(geometry.boundingSphere!.radius, 1, tolerance: 0.001)
    }
}
