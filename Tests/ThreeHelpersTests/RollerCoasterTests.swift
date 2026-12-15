import CoreGraphics
import Testing
import ThreeCore
import ThreeCurves
import ThreeGeometries
import ThreeHelpers
import ThreeMath
import ThreeObjects

@MainActor
@Suite("RollerCoaster geometries")
struct RollerCoasterTests {
    private func makeCurve() -> CatmullRomCurve3 {
        CatmullRomCurve3([
            Vector3(0, 0, 0),
            Vector3(10, 12, 0),
            Vector3(20, 0, 10),
            Vector3(30, 5, 20),
        ])
    }

    @Test("Track geometry has position, normal, and color attributes")
    func trackGeometry() {
        let geometry = RollerCoasterGeometry(makeCurve(), 12)
        #expect(geometry.type == "RollerCoasterGeometry")
        #expect(geometry.isRollerCoasterGeometry)
        let position = geometry.attributes["position"]
        let normal = geometry.attributes["normal"]
        let color = geometry.attributes["color"]
        #expect((position?.count ?? 0) > 0)
        #expect(position?.count == normal?.count)
        #expect(position?.count == color?.count)
        #expect((position?.count ?? 0) % 3 == 0)
        #expect(geometry.boundingSphere == nil)
    }

    @Test("Lifter and shadow geometries build triangle sets")
    func lifterAndShadowGeometry() {
        let lifter = RollerCoasterLiftersGeometry(makeCurve(), 12)
        #expect(lifter.type == "RollerCoasterLiftersGeometry")
        #expect(lifter.isRollerCoasterLiftersGeometry)
        let lifterPosition = lifter.attributes["position"]
        #expect((lifterPosition?.count ?? 0) > 0)
        #expect(lifterPosition?.count == lifter.attributes["normal"]?.count)
        let shadow = RollerCoasterShadowGeometry(makeCurve(), 12)
        #expect(shadow.type == "RollerCoasterShadowGeometry")
        #expect(shadow.isRollerCoasterShadowGeometry)
        #expect(shadow.attributes["position"]?.count == 12 * 6)
    }

    @Test("Sky geometry has 100 quads")
    func skyGeometry() {
        let geometry = SkyGeometry()
        #expect(geometry.type == "SkyGeometry")
        #expect(geometry.isSkyGeometry)
        #expect(geometry.attributes["position"]?.count == 600)
    }

    @Test("Tree geometry colors match positions")
    func treesGeometry() {
        let landscape = Mesh(PlaneGeometry(600, 600))
        landscape.rotation.x = -CGFloat.pi / 2
        landscape.updateMatrixWorld(true)
        let geometry = TreesGeometry(landscape)
        #expect(geometry.type == "TreesGeometry")
        #expect(geometry.isTreesGeometry)
        let position = geometry.attributes["position"]
        let color = geometry.attributes["color"]
        #expect((position?.count ?? 0) > 0)
        #expect(position?.count == color?.count)
        #expect((position?.count ?? 0) % 12 == 0)
    }
}
