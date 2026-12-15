import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("ClippingGroup")
struct ClippingGroupTests {
    @Test("Extending")
    func extending() {
        let group = ClippingGroup()
        let base: Group = group
        let root: Object3D = group
        #expect(base === group)
        #expect(root === group)
    }

    @Test("type")
    func type() {
        let group = ClippingGroup()
        #expect(group.type == "ClippingGroup")
        #expect(group.isClippingGroup)
    }

    @Test("defaults")
    func defaults() {
        let group = ClippingGroup()
        #expect(group.clippingPlanes.isEmpty)
        #expect(group.enabled)
        #expect(!group.clipIntersection)
        #expect(!group.clipShadows)
    }

    @Test("clippingPlanes")
    func clippingPlanes() {
        let group = ClippingGroup()
        group.clippingPlanes = [Plane(Vector3(1, 0, 0), 0)]
        #expect(group.clippingPlanes.count == 1)
    }
}
