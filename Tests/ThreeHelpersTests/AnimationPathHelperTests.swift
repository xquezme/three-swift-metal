import Testing
import ThreeAnimation
import ThreeCore
import ThreeHelpers
import ThreeMath

@MainActor
@Suite("AnimationPathHelper")
struct AnimationPathHelperTests {
    @Test("Samples position track and creates markers")
    func samplesPath() {
        let object = Object3D()
        object.name = "Runner"
        let track = VectorKeyframeTrack("\(object.uuid).position", [0, 1], [0, 0, 0, 4, 0, 0])
        let clip = AnimationClip("Move", 1, [track])
        let helper = AnimationPathHelper(
            root: object,
            clip: clip,
            object: object,
            options: .init(divisions: 4),
        )
        #expect(helper.isAnimationPathHelper)
        #expect(helper.line.geometry.getAttribute("position")?.count == 5)
        #expect(helper.points?.geometry.getAttribute("position")?.count == 2)
        helper.setColor(Color(0x00ff00))
        helper.setMarkerColor(Color(0xff0000))
        helper.dispose()
    }
}
