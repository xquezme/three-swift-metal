import CoreGraphics
import Testing
import ThreeHelpers
import ThreeMath

@MainActor
@Suite("SculptorUtils")
struct SculptorUtilsTests {
    @Test("Handles array edits and ray triangle intersection")
    func sculptorUtils() {
        var array = [1, 2, 3, 2]
        SculptorUtils.replaceElement(&array, 2, 9)
        #expect(array == [1, 9, 3, 2])
        SculptorUtils.removeElement(&array, 2)
        #expect(array == [1, 9, 3])
        var dupes = [3, 1, 3, 2, 1]
        SculptorUtils.tidy(&dupes)
        #expect(dupes == [1, 2, 3])
        let origin = Vector3(0, 0, -1)
        let direction = Vector3(0, 0, 1)
        let v1 = Vector3(-1, -1, 0)
        let v2 = Vector3(1, -1, 0)
        let v3 = Vector3(0, 1, 0)
        var hit = Vector3()
        let t = SculptorUtils.intersectionRayTriangle(origin, direction, v1, v2, v3, &hit)
        #expect(abs(t - 1) < 1e-5)
        #expect(abs(hit.z) < 1e-5)
        #expect(SculptorUtils.triangleInsideSphere(Vector3(0, 0, 0.1), 0.25, v1, v2, v3))
        #expect(SculptorUtils.falloff(0) == 1)
        #expect(SculptorUtils.falloff(1) == 0)
        #expect(SculptorUtils.sqrDist(Vector3(0, 0, 0), Vector3(1, 2, 2)) == 9)
        #expect(SculptorUtils.TRI_INDEX == 4_294_967_295)
        #expect(SculptorUtils.MAX_FLAG == 0x7fff_ffff)
        #expect(SculptorUtils.getMemory(10) >= 10)
    }
    @Test("Intersects extremely small and large triangle scales")
    func scaledTriangle() {
        var hit = Vector3()
        let tiny: CGFloat = 1e-20
        let t = SculptorUtils.intersectionRayTriangle(
            Vector3(0, 0, -1),
            Vector3(0, 0, 1),
            Vector3(-tiny, -tiny, 0),
            Vector3(tiny, -tiny, 0),
            Vector3(0, tiny, 0),
            &hit,
        )
        #expect(abs(t - 1) < 0.01)
        let huge: CGFloat = 1e20
        let t2 = SculptorUtils.intersectionRayTriangle(
            Vector3(0, 0, -1),
            Vector3(0, 0, 1),
            Vector3(-huge, -huge, 0),
            Vector3(huge, -huge, 0),
            Vector3(0, huge, 0),
            &hit,
        )
        #expect(abs(t2 - 1) < 0.01)
        let miss = SculptorUtils.intersectionRayTriangle(
            Vector3(0, 0, -1),
            Vector3(0, 0, 1),
            Vector3(1, 1, 0),
            Vector3(2, 1, 0),
            Vector3(1, 2, 0),
            &hit,
        )
        #expect(miss == -1)
    }
}
