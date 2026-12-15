import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("InstancedBufferGeometry")
struct InstancedBufferGeometryTests {
    @Test("Extending")
    func extending() {
        let object = InstancedBufferGeometry()
        #expect((object as Any) is BufferGeometry, "InstancedBufferGeometry extends from BufferGeometry")
    }

    @Test("Instancing")
    func instancing() {
        let object = InstancedBufferGeometry()
        #expect(object.instanceCount == .infinity)
        #expect(object.type == "InstancedBufferGeometry")
        #expect(object.isInstancedBufferGeometry)
        #expect(object.isBufferGeometry)
    }

    @Test("type")
    func type() {
        let object = InstancedBufferGeometry()
        #expect(object.type == "InstancedBufferGeometry")
    }

    @Test("copy and clone")
    func copyAndClone() {
        let source = InstancedBufferGeometry()
        source.instanceCount = 12
        source.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3))
        source.setIndex([0, 1, 2])

        let copy = InstancedBufferGeometry()
        copy.copy(source)
        #expect(copy.instanceCount == 12)
        #expect(copy.getAttribute("position") != nil)
        #expect(copy.groups == source.groups)
        #expect(copy !== source)

        let cloned = source.clone()
        #expect((cloned as Any) is InstancedBufferGeometry)
        #expect(cloned.instanceCount == 12)
        #expect(cloned.type == "InstancedBufferGeometry")
        #expect(cloned.id != source.id)
        #expect(cloned.uuid != source.uuid)
    }

    @Test("toJSON")
    func toJSON() {
        let geometry = InstancedBufferGeometry()
        geometry.instanceCount = 4
        let json = geometry.toJSON()
        #expect(json["instanceCount"] as? CGFloat == 4)
        #expect(json["isInstancedBufferGeometry"] as? Bool == true)
        #expect(json["type"] as? String == "InstancedBufferGeometry")
    }
}
