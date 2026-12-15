import Testing
import ThreeGeometries
import ThreeMath

@Suite("GeometryUtils")
struct GeometryUtilsTests {
    @Test("Generates Hilbert curves")
    func hilbert() {
        let flat = GeometryUtils.hilbert2D(size: 10, iterations: 1)
        #expect(flat.count == 16)
        #expect(flat[0] == Vector3(-7.5, 0, -7.5))
        let spatial = GeometryUtils.hilbert3D(size: 10, iterations: 1)
        #expect(spatial.count == 64)
        #expect(spatial[0] == Vector3(-7.5, 7.5, -7.5))
    }

    @Test("Generates a Gosper island")
    func gosper() {
        let points = GeometryUtils.gosper(size: 1)
        #expect(points.count > 3)
        #expect(points.count % 3 == 0)
        #expect(points[0] == 0 && points[1] == 0 && points[2] == 0)
    }
}
