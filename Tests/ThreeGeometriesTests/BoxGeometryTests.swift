import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("BoxGeometry")
struct BoxGeometryTests {
    private func makeGeometries() -> [BoxGeometry] {
        [
            BoxGeometry(),
            BoxGeometry(10, 20, 30),
            BoxGeometry(10, 20, 30, 2, 3, 4),
        ]
    }

    @Test("Extending")
    func extending() {
        let object = BoxGeometry()
        #expect((object as Any) is BufferGeometry, "BoxGeometry extends from BufferGeometry")
    }

    @Test("Instancing")
    func instancing() {
        let object = BoxGeometry()
        #expect(object.type == "BoxGeometry")
    }

    @Test("type")
    func type() {
        let object = BoxGeometry()
        #expect(object.type == "BoxGeometry", "BoxGeometry.type should be BoxGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("parameters and attributes")
    func parametersAndAttributes() {
        let geometry = BoxGeometry()
        #expect(geometry.isBoxGeometry)
        #expect(
            geometry.parameters
                == BoxGeometry.Parameters(
                    width: 1,
                    height: 1,
                    depth: 1,
                    widthSegments: 1,
                    heightSegments: 1,
                    depthSegments: 1,
                )
        )
        #expect(geometry.getAttribute("position")?.count == 24)
        #expect(geometry.getIndex()?.count == 36)
        #expect(geometry.getAttribute("normal")?.count == 24)
        #expect(geometry.getAttribute("uv")?.count == 24)
        #expect(geometry.getAttribute("uv")?.itemSize == 2)
        #expect(geometry.groups.count == 6)
        #expect(geometry.groups.map(\.materialIndex) == [0, 1, 2, 3, 4, 5])
        #expect(geometry.groups.allSatisfy { $0.count == 6 })

        geometry.computeBoundingBox()
        #expect(geometry.boundingBox?.min == Vector3(-0.5, -0.5, -0.5))
        #expect(geometry.boundingBox?.max == Vector3(0.5, 0.5, 0.5))

        let split = BoxGeometry(10, 20, 30, 2, 3, 4)
        // widthSegments 2, heightSegments 3, depthSegments 4
        let splitVertexCount = 2 * ((4 + 1) * (3 + 1) + (2 + 1) * (4 + 1) + (2 + 1) * (3 + 1))
        let splitQuadCount = 2 * (4 * 3 + 2 * 4 + 2 * 3)
        #expect(split.getAttribute("position")?.count == splitVertexCount)
        #expect(split.getIndex()?.count == splitQuadCount * 6)
    }

    @Test("toJSON: parametric serialization for untransformed geometry")
    func toJSONParametric() {
        let geometry = BoxGeometry(10, 20, 30)
        let json = geometry.toJSON()

        #expect(geometry._transformed == false, "_transformed defaults to false")
        #expect(json["type"] as? String == "BoxGeometry", "type is preserved")
        #expect(json["width"] as? CGFloat == 10, "width is serialized")
        #expect(json["height"] as? CGFloat == 20, "height is serialized")
        #expect(json["depth"] as? CGFloat == 30, "depth is serialized")
        #expect(json["data"] == nil, "attribute data is not serialized")
    }

    @Test("toJSON: attribute serialization after translate()")
    func toJSONAfterTranslate() {
        let geometry = BoxGeometry(10, 20, 30)
        geometry.translate(1, 2, 3)
        let json = geometry.toJSON()

        #expect(geometry._transformed == true, "_transformed is true after translate()")
        #expect(json["type"] as? String == "BufferGeometry", "type is downgraded to BufferGeometry")
        #expect(json["width"] == nil, "parameters are not serialized")
        let data = json["data"] as? [String: Any]
        let attributes = data?["attributes"] as? [String: Any]
        #expect(attributes?["position"] != nil, "attribute data is serialized")
    }

    @Test("toJSON: clone of a transformed geometry preserves _transformed")
    func toJSONCloneTransformed() {
        let source = BoxGeometry(10, 20, 30)
        source.translate(1, 2, 3)
        let clone = source.clone()
        let json = clone.toJSON()

        #expect(clone._transformed == true, "_transformed propagates through copy()")
        #expect(json["type"] as? String == "BufferGeometry")
        let data = json["data"] as? [String: Any]
        let attributes = data?["attributes"] as? [String: Any]
        #expect(attributes?["position"] != nil)
    }
}
