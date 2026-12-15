import Testing
import ThreeAnimation

@MainActor
@Suite("NumberKeyframeTrack")
struct NumberKeyframeTrackTests {
    @Test("Extending")
    func extending() {
        let object = NumberKeyframeTrack(".material.opacity", [0, 1], [0, 0.5])
        let base: KeyframeTrack = object
        #expect(base === object, "NumberKeyframeTrack extends from KeyframeTrack")
    }

    @Test("Instancing")
    func instancing() {
        let object = NumberKeyframeTrack(".material.opacity", [0, 1], [0, 0.5])
        #expect(object.ValueTypeName == "number")

        let objectAll = NumberKeyframeTrack(
            ".material.opacity",
            [0, 1],
            [0, 0.5],
            NumberKeyframeTrack.DefaultInterpolation,
        )
        #expect(objectAll.name == ".material.opacity")
        #expect(objectAll.getValueSize() == 1)
    }
}
