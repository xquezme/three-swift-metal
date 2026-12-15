import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("CircleGeometry")
struct CircleGeometryTests {
    private func makeGeometries() -> [CircleGeometry] {
        [
            CircleGeometry(),
            CircleGeometry(10),
            CircleGeometry(10, 20),
            CircleGeometry(10, 20, 0.1),
            CircleGeometry(10, 20, 0.1, 0.2),
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((CircleGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(CircleGeometry().type == "CircleGeometry")
    }

    @Test("type")
    func type() {
        #expect(CircleGeometry().type == "CircleGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("attributes and bounds")
    func attributesAndBounds() {
        let geometry = CircleGeometry()
        #expect(geometry.isCircleGeometry)
        #expect(
            geometry.parameters
                == CircleGeometry.Parameters(radius: 1, segments: 32, thetaStart: 0, thetaLength: .pi * 2)
        )
        #expect(geometry.getAttribute("position")?.count == 34)
        #expect(geometry.getIndex()?.count == 96)
        #expect(geometry.getAttribute("normal")?.count == 34)
        #expect(geometry.getAttribute("uv")?.count == 34)
        #expect(geometry.groups.isEmpty)

        let normals = geometry.getAttribute("normal")!.array.toArray()
        for index in stride(from: 0, to: normals.count, by: 3) {
            #expect(normals[index] == 0 && normals[index + 1] == 0 && normals[index + 2] == 1)
        }
        geometry.computeBoundingBox()
        expectClose(geometry.boundingBox!.min.x, -1, tolerance: 0.0001)
        expectClose(geometry.boundingBox!.max.x, 1, tolerance: 0.0001)
        expectClose(geometry.boundingBox!.min.y, -1, tolerance: 0.0001)
        expectClose(geometry.boundingBox!.max.y, 1, tolerance: 0.0001)

        let segment = CircleGeometry(1, 4, 0, .pi / 2)
        #expect(segment.getAttribute("position")?.count == 6)
        #expect(segment.getIndex()?.count == 12)
    }
}
