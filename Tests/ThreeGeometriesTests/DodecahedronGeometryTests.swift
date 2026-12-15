import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("DodecahedronGeometry")
struct DodecahedronGeometryTests {
    @Test("Extending")
    func extending() {
        #expect((DodecahedronGeometry() as Any) is PolyhedronGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(DodecahedronGeometry().type == "DodecahedronGeometry")
    }

    @Test("type")
    func type() {
        #expect(DodecahedronGeometry().type == "DodecahedronGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests([
            DodecahedronGeometry(),
            DodecahedronGeometry(10),
            DodecahedronGeometry(10, 0),
        ])
    }

    @Test("attributes and bounds")
    func attributesAndBounds() {
        let geometry = DodecahedronGeometry()
        #expect(geometry.isDodecahedronGeometry)
        #expect(geometry.parameters.radius == 1)
        #expect(geometry.parameters.detail == 0)
        #expect(geometry.getAttribute("position")?.count == 108)
        #expect(geometry.getAttribute("normal")?.count == 108)
        #expect(DodecahedronGeometry(1, 1).getAttribute("position")?.count == 432)

        geometry.computeBoundingSphere()
        expectClose(geometry.boundingSphere!.radius, 1, tolerance: 0.001)
    }
}
