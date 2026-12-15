import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("ConeGeometry")
struct ConeGeometryTests {
    @Test("Extending")
    func extending() {
        let object = ConeGeometry()
        #expect((object as Any) is CylinderGeometry, "ConeGeometry extends from CylinderGeometry")
        #expect((object as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        let object = ConeGeometry()
        #expect(object.type == "ConeGeometry")
    }

    @Test("type")
    func type() {
        let object = ConeGeometry()
        #expect(object.type == "ConeGeometry", "ConeGeometry.type should be ConeGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests([ConeGeometry()])
    }

    @Test("attributes, groups and bounds")
    func attributesGroupsAndBounds() {
        let geometry = ConeGeometry()
        #expect(geometry.isConeGeometry)
        #expect(geometry.isCylinderGeometry)
        #expect(geometry.parameters.radius == 1)
        #expect(geometry.parameters.height == 1)
        #expect(geometry.parameters.radialSegments == 32)
        #expect(geometry.parameters.heightSegments == 1)
        #expect(geometry.parameters.openEnded == false)
        // The top cap is skipped for a zero top radius; torso and bottom cap remain.
        #expect(geometry.groups.count == 2)
        #expect(geometry.groups.map(\.materialIndex) == [0, 2])

        geometry.computeBoundingBox()
        expectClose(geometry.boundingBox!.min.y, -0.5, tolerance: 0.001)
        expectClose(geometry.boundingBox!.max.y, 0.5, tolerance: 0.001)
        expectClose(geometry.boundingBox!.max.x, 1, tolerance: 0.001)

        let json = geometry.toJSON()
        #expect(json["type"] as? String == "ConeGeometry")
        #expect(json["radius"] as? CGFloat == 1)
        #expect(json["radiusTop"] == nil)
    }
}
