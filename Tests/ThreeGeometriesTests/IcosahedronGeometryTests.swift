import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("IcosahedronGeometry")
struct IcosahedronGeometryTests {
    @Test("Extending")
    func extending() {
        #expect((IcosahedronGeometry() as Any) is PolyhedronGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(IcosahedronGeometry().type == "IcosahedronGeometry")
    }

    @Test("type")
    func type() {
        #expect(IcosahedronGeometry().type == "IcosahedronGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests([
            IcosahedronGeometry(),
            IcosahedronGeometry(10),
            IcosahedronGeometry(10, 0),
        ])
    }

    @Test("attributes and bounds")
    func attributesAndBounds() {
        let geometry = IcosahedronGeometry()
        #expect(geometry.isIcosahedronGeometry)
        #expect(geometry.parameters.radius == 1)
        #expect(geometry.parameters.detail == 0)
        #expect(geometry.getAttribute("position")?.count == 60)
        #expect(geometry.getAttribute("normal")?.count == 60)
        #expect(IcosahedronGeometry(1, 1).getAttribute("position")?.count == 240)

        geometry.computeBoundingSphere()
        expectClose(geometry.boundingSphere!.radius, 1, tolerance: 0.001)
    }
}
