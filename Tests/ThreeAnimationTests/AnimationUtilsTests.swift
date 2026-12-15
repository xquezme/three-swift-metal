import CoreGraphics
import Foundation
import Testing
import ThreeAnimation
import ThreeMath

@MainActor
@Suite("AnimationUtils")
struct AnimationUtilsTests {
    @Test("arraySlice")
    func arraySlice() {
        let values: [CGFloat] = [0, 1, 2, 3, 4]
        #expect(AnimationUtils.arraySlice(values, 1, 4) == [1, 2, 3])
        #expect(AnimationUtils.arraySlice(values, 0, 10) == [0, 1, 2, 3, 4])
        #expect(AnimationUtils.arraySlice(values, -2, 5) == [3, 4])
        #expect(AnimationUtils.arraySlice(values, 3, 1).isEmpty)
        #expect(AnimationUtils.arraySlice([String](), 0, 1).isEmpty)
    }

    @Test("flattenJSON arrays")
    func flattenJSONArrays() {
        let keys: [[String: Any]] = [
            ["time": CGFloat(0), "value": [CGFloat(1), 2]],
            ["time": CGFloat(1), "value": [CGFloat(3), 4]],
        ]
        var times: [CGFloat] = []
        var values: [CGFloat] = []
        AnimationUtils.flattenJSON(keys, &times, &values, "value")
        #expect(times == [0, 1])
        #expect(values == [1, 2, 3, 4])
    }

    @Test("flattenJSON scalars")
    func flattenJSONScalars() {
        let keys: [[String: Any]] = [
            ["time": CGFloat(0), "value": CGFloat(0.5)],
            ["time": CGFloat(1), "value": CGFloat(1.5)],
        ]
        var times: [CGFloat] = []
        var values: [CGFloat] = []
        AnimationUtils.flattenJSON(keys, &times, &values, "value")
        #expect(times == [0, 1])
        #expect(values == [0.5, 1.5])
    }

    @Test("flattenJSON vectors and leading empty keys")
    func flattenJSONVectors() {
        let keys: [[String: Any]] = [
            ["time": CGFloat(0)],
            ["time": CGFloat(1), "value": Vector3(1, 2, 3)],
            ["time": CGFloat(2), "value": Vector3(4, 5, 6)],
        ]
        var times: [CGFloat] = []
        var values: [CGFloat] = []
        AnimationUtils.flattenJSON(keys, &times, &values, "value")
        #expect(times == [1, 2])
        #expect(values == [1, 2, 3, 4, 5, 6])
    }

    @Test("flattenJSON no data")
    func flattenJSONNoData() {
        var times: [CGFloat] = []
        var values: [CGFloat] = []
        AnimationUtils.flattenJSON([["time": CGFloat(0)]], &times, &values, "value")
        #expect(times.isEmpty)
        #expect(values.isEmpty)
    }

    @Test("getKeyframeOrder and sortedArray")
    func keyframeOrder() {
        let times: [CGFloat] = [2, 0, 1]
        let order = AnimationUtils.getKeyframeOrder(times)
        #expect(order == [1, 2, 0])
        let values: [CGFloat] = [20, 21, 0, 1, 10, 11]
        let sorted = AnimationUtils.sortedArray(values, 2, order)
        #expect(sorted == [0, 1, 10, 11, 20, 21])
    }

    @Test("hasTangents")
    func hasTangents() {
        #expect(!AnimationUtils.hasTangents(nil))
        #expect(!AnimationUtils.hasTangents(KeyframeTrackSettings(inTangents: [0], outTangents: nil)))
        #expect(
            AnimationUtils.hasTangents(
                KeyframeTrackSettings(inTangents: [0], outTangents: [1])
            )
        )
    }

    @Test("subclip")
    func subclip() {
        let track = VectorKeyframeTrack(
            ".position",
            [0, 1, 2, 3],
            [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
        )
        let source = AnimationClip("walk", 3, [track])
        let clipped = AnimationUtils.subclip(source, "walk_mid", 1, 3, 1)
        #expect(clipped.name == "walk_mid")
        #expect(clipped.tracks.count == 1)
        let clippedTrack = clipped.tracks[0] as? VectorKeyframeTrack
        #expect(clippedTrack?.times == [0, 1])
        #expect(clippedTrack?.values == [1, 1, 1, 2, 2, 2])
        #expect(clipped.duration == 1)
        #expect(source.tracks[0].times == [0, 1, 2, 3])
    }

    @Test("subclip drops empty tracks")
    func subclipDropsEmptyTracks() {
        let track = NumberKeyframeTrack(".x", [0, 1], [0, 1])
        let source = AnimationClip("source", 1, [track])
        let clipped = AnimationUtils.subclip(source, "empty", 10, 20, 1)
        #expect(clipped.tracks.isEmpty)
        #expect(clipped.duration == 0)
    }

    @Test("makeClipAdditive")
    func makeClipAdditive() {
        let track = NumberKeyframeTrack(".position[x]", [0, 1], [2, 3])
        let clip = AnimationClip("move", 1, [track])
        let additive = AnimationUtils.makeClipAdditive(clip, 0, nil, 30)
        #expect(additive === clip)
        #expect(clip.blendMode == AdditiveAnimationBlendMode)
        #expect(track.values == [0, 1])
        #expect(track.times == [0, 1])
    }
}
