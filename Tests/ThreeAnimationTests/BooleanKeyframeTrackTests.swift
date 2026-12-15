import Testing
import ThreeAnimation

@MainActor
@Suite("BooleanKeyframeTrack")
struct BooleanKeyframeTrackTests {
    @Test("Extending")
    func extending() {
        let object = BooleanKeyframeTrack(".visible", [0, 1], [true, false])
        let base: KeyframeTrack = object
        #expect(base === object, "BooleanKeyframeTrack extends from KeyframeTrack")
    }

    @Test("Instancing")
    func instancing() {
        let object = BooleanKeyframeTrack(".visible", [0, 1], [true, false])
        #expect(object.values == [true, false])
        #expect(object.ValueTypeName == "bool")
        #expect(object.getInterpolation() == .discrete)
        #expect(BooleanKeyframeTrack.DefaultInterpolation == .discrete)
    }
}
