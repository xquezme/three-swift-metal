import Testing
import ThreeAnimation
import ThreeMath

@MainActor
@Suite("AnimationClipCreator")
struct AnimationClipCreatorTests {
    @Test("Rotation and scale clips")
    func rotationAndScale() {
        let rotation = AnimationClipCreator.CreateRotationAnimation(10, "y")
        #expect(rotation.duration == 10)
        #expect(rotation.tracks.count == 1)
        #expect(rotation.tracks[0].name == ".rotation[y]")
        #expect(rotation.tracks[0].times == [0, 10])
        let numberTrack = rotation.tracks[0] as? NumberKeyframeTrack
        #expect(numberTrack?.values == [0, 360])

        let scale = AnimationClipCreator.CreateScaleAxisAnimation(4)
        #expect(scale.tracks[0].name == ".scale[x]")
        #expect((scale.tracks[0] as? NumberKeyframeTrack)?.values == [0, 1])
    }

    @Test("Shake and pulsation clips")
    func shakeAndPulsation() {
        let shake = AnimationClipCreator.CreateShakeAnimation(2, Vector3(1, 2, 3))
        #expect(shake.duration == 2)
        #expect(shake.tracks.count == 1)
        #expect(shake.tracks[0].name == ".position")
        #expect(shake.tracks[0].times.count == 20)
        #expect((shake.tracks[0] as? VectorKeyframeTrack)?.values.count == 60)

        let pulse = AnimationClipCreator.CreatePulsationAnimation(1, Vector3(2, 2, 2))
        #expect(pulse.tracks[0].name == ".scale")
        #expect(pulse.tracks[0].times.count == 10)
        #expect((pulse.tracks[0] as? VectorKeyframeTrack)?.values.count == 30)
    }

    @Test("Visibility and material color clips")
    func visibilityAndColor() {
        let visibility = AnimationClipCreator.CreateVisibilityAnimation(2)
        #expect(visibility.tracks[0].name == ".visible")
        #expect(visibility.tracks[0].times == [0, 1, 2])
        #expect(visibility.tracks[0] is BooleanKeyframeTrack)

        let color = AnimationClipCreator.CreateMaterialColorAnimation(1, [Color(1, 0, 0), Color(0, 1, 0)])
        #expect(color.tracks[0].name == ".material.color")
        #expect(color.tracks[0].times == [0, 1])
        #expect((color.tracks[0] as? ColorKeyframeTrack)?.values == [1, 0, 0, 0, 1, 0])
    }
}
