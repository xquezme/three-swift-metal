import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("RingGeometry")
struct RingGeometryTests {
    private func makeGeometries() -> [RingGeometry] {
        [
            RingGeometry(),
            RingGeometry(10),
            RingGeometry(10, 60),
            RingGeometry(10, 60, 12),
            RingGeometry(10, 60, 12, 14),
            RingGeometry(10, 60, 12, 14, 0.1),
            RingGeometry(10, 60, 12, 14, 0.1, 2.0),
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((RingGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(RingGeometry().type == "RingGeometry")
    }

    @Test("type")
    func type() {
        #expect(RingGeometry().type == "RingGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("attributes and bounds")
    func attributesAndBounds() {
        let geometry = RingGeometry()
        #expect(geometry.isRingGeometry)
        #expect(
            geometry.parameters
                == RingGeometry.Parameters(
                    innerRadius: 0.5,
                    outerRadius: 1,
                    thetaSegments: 32,
                    phiSegments: 1,
                    thetaStart: 0,
                    thetaLength: .pi * 2,
                )
        )
        #expect(geometry.getAttribute("position")?.count == 33 * 2)
        #expect(geometry.getAttribute("normal")?.count == 33 * 2)
        #expect(geometry.getAttribute("uv")?.count == 33 * 2)
        #expect(geometry.getIndex()?.count == 32 * 6)
        #expect(geometry.groups.isEmpty)

        let segmented = RingGeometry(10, 60, 12, 14, 0.1, 2.0)
        #expect(segmented.getAttribute("position")?.count == 13 * 15)
        #expect(segmented.getIndex()?.count == 12 * 14 * 6)
    }
}
