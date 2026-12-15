import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath

@MainActor
@Suite("RoundedBoxGeometry")
struct RoundedBoxGeometryTests {
    @Test("Default parameters and rounded bounds")
    func defaults() {
        let geometry = RoundedBoxGeometry(2, 3, 4)
        #expect(geometry.isRoundedBoxGeometry)
        #expect(geometry.type == "RoundedBoxGeometry")
        #expect(geometry.parameters.width == 2)
        #expect(geometry.parameters.height == 3)
        #expect(geometry.parameters.depth == 4)
        #expect(geometry.parameters.segments == 2)
        #expect(geometry.parameters.radius == 0.1)
        let position = geometry.attributes["position"] as! BufferAttribute
        #expect(position.count == 6 * 5 * 5 * 6)
        geometry.computeBoundingBox()
        let box = geometry.boundingBox!
        #expect(abs(box.min.x + 1) < 1e-5)
        #expect(abs(box.max.x - 1) < 1e-5)
        #expect(abs(box.min.y + 1.5) < 1e-5)
        #expect(abs(box.max.y - 1.5) < 1e-5)
        #expect(abs(box.min.z + 2) < 1e-5)
        #expect(abs(box.max.z - 2) < 1e-5)
        let uv = geometry.attributes["uv"] as! BufferAttribute
        #expect(uv.count == position.count)
        #expect(uv.getX(0) >= 0 && uv.getX(0) <= 1)
        #expect(uv.getY(0) >= 0 && uv.getY(0) <= 1)
    }

    @Test("Radius clamps to half of the shortest side")
    func radiusClamp() {
        let geometry = RoundedBoxGeometry(1, 2, 3, segments: 2, radius: 5)
        #expect(geometry.parameters.radius == 0.5)
    }

    @Test("Zero segments returns a unit box")
    func zeroSegments() {
        let geometry = RoundedBoxGeometry(4, 4, 4, segments: 0)
        #expect(geometry.attributes["position"] != nil)
        #expect(geometry.index == nil)
        geometry.computeBoundingBox()
        #expect(abs(geometry.boundingBox!.max.x - 0.5) < 1e-5)
    }

    @Test("JSON factory uses stored parameters")
    func fromJSON() {
        let geometry = RoundedBoxGeometry.fromJSON([
            "width": 2,
            "height": 2,
            "depth": 2,
            "segments": 1,
            "radius": 0.25,
        ])
        #expect(geometry.parameters.width == 2)
        #expect(geometry.parameters.segments == 1)
        #expect(geometry.parameters.radius == 0.25)
    }
}
