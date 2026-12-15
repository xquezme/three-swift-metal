import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("WireframeGeometry")
struct WireframeGeometryTests {
    @Test("Extending")
    func extending() {
        #expect((WireframeGeometry() as Any) is BufferGeometry, "WireframeGeometry extends from BufferGeometry")
    }

    @Test("Instancing")
    func instancing() {
        #expect(WireframeGeometry().type == "WireframeGeometry")
    }

    @Test("type")
    func type() {
        #expect(WireframeGeometry().type == "WireframeGeometry", "WireframeGeometry.type should be WireframeGeometry")
    }

    @Test("defaults")
    func defaults() {
        let geometry = WireframeGeometry()
        #expect(geometry.isWireframeGeometry)
        #expect(geometry.parameters.geometry == nil)
        #expect(geometry.getAttribute("position") == nil)
    }

    @Test("non-indexed triangle")
    func nonIndexedTriangle() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3))
        let wireframe = WireframeGeometry(geometry)
        #expect(wireframe.getAttribute("position")?.count == 6)
        #expect(wireframe.getIndex() == nil)
    }

    @Test("indexed triangle")
    func indexedTriangle() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3))
        geometry.setIndex([0, 1, 2])
        let wireframe = WireframeGeometry(geometry)
        #expect(wireframe.getAttribute("position")?.count == 6)
    }

    @Test("box wireframe deduplicates shared edges")
    func boxWireframe() {
        let wireframe = WireframeGeometry(BoxGeometry())
        #expect(wireframe.getAttribute("position")?.count == 36)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let source = BoxGeometry()
        let wireframe = WireframeGeometry(source)
        #expect(wireframe.parameters.geometry === source)

        let copy = wireframe.clone()
        #expect((copy as Any) is WireframeGeometry)
        #expect(copy.id != wireframe.id)
        #expect(copy.parameters.geometry === source)
        #expect(copy.getAttribute("position")?.count == wireframe.getAttribute("position")?.count)
    }
}
