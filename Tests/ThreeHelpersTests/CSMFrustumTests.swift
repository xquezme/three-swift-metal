import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath
import ThreeObjects

@MainActor
@Suite("CSMFrustum")
struct CSMFrustumTests {
    @Test("Builds and splits a perspective frustum")
    func splitsFrustum() {
        let projection = PerspectiveCamera(60, 1, 1, 100).projectionMatrix
        let frustum = CSMFrustum(data: .init(projectionMatrix: projection, maxFar: 100))
        var target: [CSMFrustum] = []
        frustum.split([0.1, 0.3, 0.6, 1.0], target: &target)
        #expect(target.count == 4)
        #expect(frustum.vertices.near.count == 4)
        #expect(frustum.vertices.far.count == 4)
    }

    @Test("Supports reversed depth")
    func reversedDepth() {
        let frustum = CSMFrustum(data: .init(reversedDepth: true))
        #expect(frustum.zNear == 1)
        #expect(frustum.zFar == 0)
    }
}
