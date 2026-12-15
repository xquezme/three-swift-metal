import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("CylinderGeometry")
struct CylinderGeometryTests {
    private func makeGeometries() -> [CylinderGeometry] {
        [
            CylinderGeometry(),
            CylinderGeometry(10),
            CylinderGeometry(10, 20),
            CylinderGeometry(10, 20, 30),
            CylinderGeometry(10, 20, 30, 20),
            CylinderGeometry(10, 20, 30, 20, 30),
            CylinderGeometry(10, 20, 30, 20, 30, true),
            CylinderGeometry(10, 20, 30, 20, 30, true, 0.1),
            CylinderGeometry(10, 20, 30, 20, 30, true, 0.1, 2.0),
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((CylinderGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(CylinderGeometry().type == "CylinderGeometry")
    }

    @Test("type")
    func type() {
        #expect(CylinderGeometry().type == "CylinderGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("attributes, groups and bounds")
    func attributesGroupsAndBounds() {
        let geometry = CylinderGeometry()
        #expect(geometry.isCylinderGeometry)
        #expect(
            geometry.parameters
                == CylinderGeometry.Parameters(
                    radiusTop: 1,
                    radiusBottom: 1,
                    height: 1,
                    radialSegments: 32,
                    heightSegments: 1,
                    openEnded: false,
                    thetaStart: 0,
                    thetaLength: .pi * 2,
                )
        )
        #expect(geometry.groups.count == 3)
        #expect(geometry.groups.map(\.materialIndex) == [0, 1, 2])
        #expect(geometry.getAttribute("position")?.count == 33 * 2 + 2 * (32 + 33))
        #expect(geometry.getAttribute("normal")?.count == 33 * 2 + 2 * (32 + 33))
        #expect(geometry.getAttribute("uv")?.count == 33 * 2 + 2 * (32 + 33))
        #expect(geometry.getIndex()?.count == 32 * 6 + 32 * 3 * 2)

        geometry.computeBoundingBox()
        expectClose(geometry.boundingBox!.min.x, -1, tolerance: 0.001)
        expectClose(geometry.boundingBox!.max.x, 1, tolerance: 0.001)
        expectClose(geometry.boundingBox!.min.y, -0.5, tolerance: 0.001)
        expectClose(geometry.boundingBox!.max.y, 0.5, tolerance: 0.001)

        let open = CylinderGeometry(1, 1, 1, 16, 1, true)
        #expect(open.groups.count == 1)
        #expect(open.groups[0].materialIndex == 0)
        #expect(open.getAttribute("position")?.count == 17 * 2)
        #expect(open.getIndex()?.count == 16 * 6)
    }
}
