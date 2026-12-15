import Testing
import ThreeAnimation

@MainActor
@Suite("StringKeyframeTrack")
struct StringKeyframeTrackTests {
    @Test("Extending")
    func extending() {
        let object = StringKeyframeTrack(".name", [0, 1], ["foo", "bar"])
        let base: KeyframeTrack = object
        #expect(base === object, "StringKeyframeTrack extends from KeyframeTrack")
    }

    @Test("Instancing")
    func instancing() {
        let object = StringKeyframeTrack(".name", [0, 1], ["foo", "bar"])
        #expect(object.values == ["foo", "bar"])
        #expect(object.ValueTypeName == "string")
        #expect(object.getInterpolation() == .discrete)
    }
}
