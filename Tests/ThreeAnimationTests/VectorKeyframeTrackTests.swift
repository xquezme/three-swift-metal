import Testing
import ThreeAnimation

@MainActor
@Suite("VectorKeyframeTrack")
struct VectorKeyframeTrackTests {
    @Test("Extending")
    func extending() {
        let object = VectorKeyframeTrack(".force", [0], [0.5, 0.5, 0.5])
        let base: KeyframeTrack = object
        #expect(base === object, "VectorKeyframeTrack extends from KeyframeTrack")
    }

    @Test("Instancing")
    func instancing() {
        let object = VectorKeyframeTrack(".force", [0], [0.5, 0.5, 0.5])
        #expect(object.ValueTypeName == "vector")

        let objectAll = VectorKeyframeTrack(
            ".force",
            [0],
            [0.5, 0.5, 0.5],
            VectorKeyframeTrack.DefaultInterpolation,
        )
        #expect(objectAll.getValueSize() == 3)
    }
}
