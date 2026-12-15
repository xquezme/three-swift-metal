import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("TorusKnotGeometry")
struct TorusKnotGeometryTests {
    private func makeGeometries() -> [TorusKnotGeometry] {
        [
            TorusKnotGeometry(),
            TorusKnotGeometry(10),
            TorusKnotGeometry(10, 20),
            TorusKnotGeometry(10, 20, 30),
            TorusKnotGeometry(10, 20, 30, 10),
            TorusKnotGeometry(10, 20, 30, 10, 3, 2),
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((TorusKnotGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(TorusKnotGeometry().type == "TorusKnotGeometry")
    }

    @Test("type")
    func type() {
        #expect(TorusKnotGeometry().type == "TorusKnotGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("attributes and bounds")
    func attributesAndBounds() {
        let geometry = TorusKnotGeometry()
        #expect(geometry.isTorusKnotGeometry)
        #expect(
            geometry.parameters
                == TorusKnotGeometry.Parameters(
                    radius: 1,
                    tube: 0.4,
                    tubularSegments: 64,
                    radialSegments: 8,
                    p: 2,
                    q: 3,
                )
        )
        #expect(geometry.getAttribute("position")?.count == 65 * 9)
        #expect(geometry.getAttribute("normal")?.count == 65 * 9)
        #expect(geometry.getAttribute("uv")?.count == 65 * 9)
        #expect(geometry.getIndex()?.count == 64 * 8 * 6)
        #expect(geometry.groups.isEmpty)

        let normals = geometry.getAttribute("normal")!.array.toArray()
        for index in stride(from: 0, to: normals.count, by: 3) {
            let length = sqrt(
                normals[index] * normals[index] + normals[index + 1] * normals[index + 1] + normals[index + 2]
                    * normals[index + 2]
            )
            expectClose(length, 1, tolerance: 0.001)
        }

        geometry.computeBoundingSphere()
        expectClose(geometry.boundingSphere!.radius, 2.0, tolerance: 0.05)
    }
}
