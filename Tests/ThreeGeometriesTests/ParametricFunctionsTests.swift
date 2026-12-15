import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath

@MainActor
@Suite("ParametricFunctions")
struct ParametricFunctionsTests {
    @Test("Samples known parametric surface points")
    func samples() {
        #expect(ParametricFunctions.plane(0.25, 0.75) == Vector3(0.25, 0, 0.75))
        #expect(abs(ParametricFunctions.klein(0.5, 0.5).x) > 0)
        let mobius = ParametricFunctions.mobius(0.5, 0)
        #expect(abs(mobius.x - 2) < 1e-5)
        let volume = ParametricFunctions.mobius3d(0.5, 0)
        #expect(volume.length() > 0)
    }

    @Test("Builds a geometry from a parametric function")
    func geometry() {
        let geometry = ParametricGeometry(ParametricFunctions.klein, 4, 4)
        #expect(geometry.getAttribute("position")?.count == 25)
        #expect(geometry.getIndex()?.count == 96)
    }
}
