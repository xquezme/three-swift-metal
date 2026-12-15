import CoreGraphics
import Testing
import ThreeAnimation
import ThreeMath

@MainActor
@Suite("KeyframeTrack")
struct KeyframeTrackTests {
    @Test("Extending")
    func extending() {
        let object = NumberKeyframeTrack(".material.opacity", [0, 1], [0, 0.5])
        let base: KeyframeTrack = object
        #expect(base === object, "NumberKeyframeTrack extends from KeyframeTrack")
    }

    @Test("Instancing")
    func instancing() {
        let object = NumberKeyframeTrack(".material.opacity", [0, 1], [0, 0.5])
        #expect(object.name == ".material.opacity")
        #expect(object.times == [0, 1])
        #expect(object.values == [0, 0.5])

        let objectAll = NumberKeyframeTrack(
            ".material.opacity",
            [0, 1],
            [0, 0.5],
            NumberKeyframeTrack.DefaultInterpolation,
        )
        #expect(objectAll.getValueSize() == 1)
    }

    @Test("shift")
    func shift() {
        let track = NumberKeyframeTrack(
            ".material.opacity",
            [0, 1],
            [0, 1],
            InterpolateBezier,
        )
        track.settings = KeyframeTrackSettings(
            inTangents: [-0.5, 0, 0.5, 1],
            outTangents: [0.5, 0, 1.5, 1],
        )

        track.shift(2)

        #expect(track.settings?.inTangents == [1.5, 0, 2.5, 1])
        #expect(track.settings?.outTangents == [2.5, 0, 3.5, 1])
        var interpolant = track.createInterpolant()
        expectAnimationClose(interpolant.evaluate(2.5)[0], 0.5, tolerance: 1e-4)
    }

    @Test("validate")
    func validate() {
        let validTrack = NumberKeyframeTrack(".material.opacity", [0, 1], [0, 0.5])
        let invalidTrack = NumberKeyframeTrack(".material.opacity", [0, 1], [0, .nan])

        #expect(validTrack.validate())
        #expect(!invalidTrack.validate())
    }

    @Test("optimize")
    func optimize() {
        let track = NumberKeyframeTrack(".material.opacity", [0, 1, 2, 3, 4], [0, 0, 0, 0, 1])

        #expect(track.values.count == 5)

        track.optimize()

        #expect(track.times == [0, 3, 4])
        #expect(track.values == [0, 0, 1])
    }

    @Test("scale and trim")
    func scaleAndTrim() {
        let track = NumberKeyframeTrack(".position[x]", [0, 1, 2, 3], [0, 10, 20, 30])
        track.scale(0.5)
        #expect(track.times == [0, 0.5, 1, 1.5])
        track.shift(1)
        #expect(track.times == [1, 1.5, 2, 2.5])
        track.trim(1.5, 2.0)
        #expect(track.times == [1.5, 2])
        #expect(track.values == [10, 20])
    }

    @Test("trim keeps one keyframe when range is empty")
    func trimEmptyRange() {
        let track = VectorKeyframeTrack(
            ".position",
            [0, 1, 2],
            [0, 0, 0, 1, 1, 1, 2, 2, 2],
        )
        track.trim(10, 20)
        #expect(track.times.count == 1)
        #expect(track.values.count == 3)
    }

    @Test("getValueSize")
    func getValueSize() {
        let number = NumberKeyframeTrack(".x", [0, 1], [0, 1])
        #expect(number.getValueSize() == 1)
        let vector = VectorKeyframeTrack(".position", [0, 1], [0, 0, 0, 1, 2, 3])
        #expect(vector.getValueSize() == 3)
        let quaternion = QuaternionKeyframeTrack(
            ".quaternion",
            [0, 1],
            [0, 0, 0, 1, 0, 0, 1, 0],
        )
        #expect(quaternion.getValueSize() == 4)
        let color = ColorKeyframeTrack(".material.color", [0, 1], [0, 0, 0, 1, 1, 1])
        #expect(color.getValueSize() == 3)
    }

    @Test("setInterpolation")
    func setInterpolation() {
        let track = NumberKeyframeTrack(".material.opacity", [0, 1], [0, 1])
        #expect(track.getInterpolation() == .linear)
        #expect(track.setInterpolation(.discrete) === track)
        #expect(track.getInterpolation() == .discrete)
        track.setInterpolation(.smooth)
        #expect(track.getInterpolation() == .smooth)
        track.setInterpolation(.bezier)
        #expect(track.getInterpolation() == .bezier)
    }

    @Test("unsupported interpolation falls back")
    func unsupportedInterpolation() {
        let quaternion = QuaternionKeyframeTrack(
            ".quaternion",
            [0, 1],
            [0, 0, 0, 1, 0, 0, 1, 0],
            .smooth,
        )
        #expect(quaternion.getInterpolation() == .linear)

        let boolean = BooleanKeyframeTrack(".visible", [0, 1], [true, false])
        #expect(boolean.getInterpolation() == .discrete)
        boolean.setInterpolation(.linear)
        #expect(boolean.getInterpolation() == .discrete)
    }

    @Test("clone")
    func clone() {
        let track = NumberKeyframeTrack(".position[x]", [0, 1], [0, 5], .smooth)
        track.settings = KeyframeTrackSettings(inTangents: [0, 0, 1, 1], outTangents: [0, 0, 1, 1])
        let copy = track.clone()
        #expect(copy !== track)
        #expect(copy.name == track.name)
        #expect(copy.times == track.times)
        #expect((copy as? NumberKeyframeTrack)?.values == [0, 5])
        #expect(copy.getInterpolation() == .smooth)
        #expect(copy.settings == track.settings)
        copy.times[0] = 5
        #expect(track.times[0] == 0)
    }

    @Test("toJSON")
    func toJSON() {
        let track = NumberKeyframeTrack(".position[x]", [0, 1], [0, 5], .discrete)
        let json = KeyframeTrack.toJSON(track)
        #expect(json["name"] as? String == ".position[x]")
        #expect(json["type"] as? String == "number")
        #expect(json["times"] as? [CGFloat] == [0, 1])
        #expect(json["values"] as? [CGFloat] == [0, 5])
        #expect(json["interpolation"] as? Int == InterpolateDiscrete.rawValue)
    }
}
