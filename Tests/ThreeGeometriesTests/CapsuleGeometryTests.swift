import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("CapsuleGeometry")
struct CapsuleGeometryTests {
    private func makeGeometries() -> [CapsuleGeometry] {
        [
            CapsuleGeometry(),
            CapsuleGeometry(2),
            CapsuleGeometry(2, 2),
            CapsuleGeometry(2, 2, 20),
            CapsuleGeometry(2, 2, 20, 20),
            CapsuleGeometry(2, 2, 20, 20, 1),
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((CapsuleGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(CapsuleGeometry().type == "CapsuleGeometry")
    }

    @Test("type")
    func type() {
        #expect(CapsuleGeometry().type == "CapsuleGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("attributes and bounds")
    func attributesAndBounds() {
        let geometry = CapsuleGeometry(1, 2, 4, 8, 1)
        #expect(geometry.isCapsuleGeometry)
        #expect(
            geometry.parameters
                == CapsuleGeometry.Parameters(
                    radius: 1,
                    height: 2,
                    capSegments: 4,
                    radialSegments: 8,
                    heightSegments: 1,
                )
        )
        let verticalSegments = 4 * 2 + 1
        let expectedVertices = (verticalSegments + 1) * (8 + 1)
        #expect(geometry.getAttribute("position")?.count == expectedVertices)
        #expect(geometry.getAttribute("normal")?.count == expectedVertices)
        #expect(geometry.getAttribute("uv")?.count == expectedVertices)
        #expect(geometry.getIndex()?.count == verticalSegments * 8 * 6)

        geometry.computeBoundingBox()
        let box = geometry.boundingBox!
        expectClose(box.min.x, -1, tolerance: 0.001)
        expectClose(box.max.x, 1, tolerance: 0.001)
        expectClose(box.min.z, -1, tolerance: 0.001)
        expectClose(box.max.z, 1, tolerance: 0.001)
        expectClose(box.min.y, -2, tolerance: 0.001)
        expectClose(box.max.y, 2, tolerance: 0.001)

        let normals = geometry.getAttribute("normal")!.array.toArray()
        for index in stride(from: 0, to: normals.count, by: 3) {
            let length = sqrt(
                normals[index] * normals[index] + normals[index + 1] * normals[index + 1] + normals[index + 2]
                    * normals[index + 2]
            )
            expectClose(length, 1, tolerance: 0.001)
        }
    }
}
