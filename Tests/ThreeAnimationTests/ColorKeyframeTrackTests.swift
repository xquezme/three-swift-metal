import Testing
import ThreeAnimation

@MainActor
@Suite("ColorKeyframeTrack")
struct ColorKeyframeTrackTests {
    @Test("Extending")
    func extending() {
        let object = ColorKeyframeTrack(".material.diffuse", [0, 1], [0, 0.5, 1.0])
        let base: KeyframeTrack = object
        #expect(base === object, "ColorKeyframeTrack extends from KeyframeTrack")
    }

    @Test("Instancing")
    func instancing() {
        let object = ColorKeyframeTrack(".material.diffuse", [0, 1], [0, 0.5, 1.0])
        #expect(object.ValueTypeName == "color")

        let objectAll = ColorKeyframeTrack(
            ".material.diffuse",
            [0, 1],
            [0, 0.5, 1.0, 0, 1, 0],
            ColorKeyframeTrack.DefaultInterpolation,
        )
        #expect(objectAll.getValueSize() == 3)
    }
}
