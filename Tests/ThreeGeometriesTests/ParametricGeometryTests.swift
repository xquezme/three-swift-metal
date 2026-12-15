import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("ParametricGeometry")
struct ParametricGeometryTests {
    @Test("Defaults and surface sampling")
    func defaults() {
        let geometry = ParametricGeometry()
        #expect(geometry.type == "ParametricGeometry")
        #expect(geometry.isParametricGeometry)
        #expect(geometry.slices == 8)
        #expect(geometry.stacks == 8)
        #expect(geometry.getAttribute("position")?.count == 81)
        #expect(geometry.getAttribute("normal")?.count == 81)
        #expect(geometry.getAttribute("uv")?.count == 81)
        #expect(geometry.getIndex()?.count == 384)
    }

    @Test("Custom function and copy")
    func customFunction() {
        let geometry = ParametricGeometry(
            { u, v in
                Vector3(u * 2, v * 3, sin(u) * cos(v))
            },
            4,
            3,
        )
        #expect(geometry.slices == 4)
        #expect(geometry.stacks == 3)
        #expect(geometry.getAttribute("position")?.count == 20)
        #expect(geometry.getIndex()?.count == 72)
        let copy = ParametricGeometry()
        copy.copy(geometry)
        #expect(copy.slices == 4)
        #expect(copy.stacks == 3)
        #expect(copy.getAttribute("position")?.count == 20)
        #expect(copy.getIndex()?.count == 72)
    }
}
