import CoreGraphics
import Testing
import ThreeAnimation
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("AnimationClip")
struct AnimationClipTests {
    @Test("Instancing")
    func instancing() {
        let clip = AnimationClip("clip1", 1000, [])
        #expect(clip.name == "clip1")
        #expect(clip.duration == 1000)
        #expect(clip.tracks.isEmpty)
        #expect(!clip.uuid.isEmpty)
        #expect(clip.blendMode == NormalAnimationBlendMode)
    }

    @Test("name")
    func name() {
        let clip = AnimationClip("clip1", 1000, [])
        #expect(clip.name == "clip1", "AnimationClip can be named")
    }

    @Test("resetDuration")
    func resetDuration() {
        let track1 = NumberKeyframeTrack(".position[x]", [0, 1], [0, 1])
        let track2 = NumberKeyframeTrack(".position[y]", [0, 4], [0, 2])
        let clip = AnimationClip("clip", -1, [track1, track2])
        #expect(clip.duration == 4)
        track1.times = [0, 2]
        track1.values = [0, 2]
        let returned = clip.resetDuration()
        #expect(returned === clip)
        #expect(clip.duration == 4)
        track2.times = [0, 6]
        track2.values = [0, 3]
        clip.resetDuration()
        #expect(clip.duration == 6)
    }

    @Test("trim")
    func trim() {
        let track = NumberKeyframeTrack(".position[x]", [0, 1, 2, 3], [0, 1, 2, 3])
        let clip = AnimationClip("clip", 2, [track])
        let returned = clip.trim()
        #expect(returned === clip)
        #expect(track.times == [0, 1, 2])
        #expect(track.values == [0, 1, 2])
    }

    @Test("validate")
    func validate() {
        let validTrack = NumberKeyframeTrack(".position[x]", [0, 1], [0, 1])
        let validClip = AnimationClip("clip", 1, [validTrack])
        #expect(validClip.validate())

        let invalidTrack = NumberKeyframeTrack(".position[x]", [0, 1], [0, .nan])
        let invalidClip = AnimationClip("clip", 1, [invalidTrack])
        #expect(!invalidClip.validate())
    }

    @Test("optimize")
    func optimize() {
        let track = NumberKeyframeTrack(".position[x]", [0, 1, 2, 3, 4], [0, 0, 0, 0, 1])
        let clip = AnimationClip("clip", 4, [track])
        let returned = clip.optimize()
        #expect(returned === clip)
        #expect(track.times == [0, 3, 4])
        #expect(track.values == [0, 0, 1])
    }

    @Test("clone")
    func clone() {
        let track = VectorKeyframeTrack(".position", [0, 1], [0, 0, 0, 1, 2, 3])
        let clip = AnimationClip("clip", 1, [track], AdditiveAnimationBlendMode)
        clip.userData = ["key": "value"]
        let copy = clip.clone()
        #expect(copy !== clip)
        #expect(copy.name == "clip")
        #expect(copy.duration == 1)
        #expect(copy.blendMode == AdditiveAnimationBlendMode)
        #expect(copy.tracks.count == 1)
        #expect(copy.tracks[0] !== clip.tracks[0])
        #expect((copy.tracks[0] as? VectorKeyframeTrack)?.values == [0, 0, 0, 1, 2, 3])
        #expect(copy.userData["key"] as? String == "value")
        #expect(copy.uuid != clip.uuid)
    }

    @Test("toJSON")
    func toJSON() throws {
        let track = NumberKeyframeTrack(
            ".material.opacity",
            [0, 1],
            [0, 0.5],
            InterpolateSmooth,
        )
        let clip = AnimationClip("clip", 1, [track])
        clip.userData = ["name": "Clip"]
        let json = clip.toJSON()
        #expect(json["name"] as? String == "clip")
        #expect(json["duration"] as? CGFloat == 1)
        #expect(json["uuid"] as? String == clip.uuid)
        #expect(json["blendMode"] as? Int == NormalAnimationBlendMode.rawValue)
        #expect(json["userData"] as? String == "{\"name\":\"Clip\"}")
        let tracks = json["tracks"] as? [[String: Any]]
        #expect(tracks?.count == 1)
        #expect(tracks?[0]["type"] as? String == "number")
        #expect(tracks?[0]["name"] as? String == ".material.opacity")
        #expect(tracks?[0]["interpolation"] as? Int == InterpolateSmooth.rawValue)

        let parsed = try AnimationClip.parse(json)
        #expect(parsed.name == "clip")
        #expect(parsed.duration == 1)
        #expect(parsed.uuid == clip.uuid)
        #expect(parsed.blendMode == NormalAnimationBlendMode)
        #expect(parsed.tracks.count == 1)
        let parsedTrack = parsed.tracks[0] as? NumberKeyframeTrack
        #expect(parsedTrack?.times == [0, 1])
        #expect(parsedTrack?.values == [0, 0.5])
        #expect(parsedTrack?.getInterpolation() == .smooth)
        #expect(parsed.userData["name"] as? String == "Clip")
    }

    @Test("toJSON settings and track types")
    func toJSONTrackTypes() throws {
        let booleanTrack = BooleanKeyframeTrack(".visible", [0, 1], [true, false])
        let stringTrack = StringKeyframeTrack(".name", [0, 1], ["a", "b"])
        let quaternionTrack = QuaternionKeyframeTrack(
            ".quaternion",
            [0, 1],
            [0, 0, 0, 1, 0, 0, 1, 0],
        )
        let clip = AnimationClip(
            "mixed",
            1,
            [booleanTrack, stringTrack, quaternionTrack],
        )
        let json = clip.toJSON()
        let tracks = json["tracks"] as? [[String: Any]]
        #expect(tracks?[0]["type"] as? String == "bool")
        #expect(tracks?[1]["type"] as? String == "string")
        #expect(tracks?[2]["type"] as? String == "quaternion")

        let parsed = try AnimationClip.parse(json)
        #expect(parsed.tracks.count == 3)
        #expect(parsed.tracks[0] is BooleanKeyframeTrack)
        #expect((parsed.tracks[0] as? BooleanKeyframeTrack)?.values == [true, false])
        #expect(parsed.tracks[1] is StringKeyframeTrack)
        #expect((parsed.tracks[1] as? StringKeyframeTrack)?.values == ["a", "b"])
        #expect(parsed.tracks[2] is QuaternionKeyframeTrack)
    }

    @Test("toJSON Bezier settings")
    func toJSONBezierSettings() throws {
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
        let clip = AnimationClip("bezier", 1, [track])
        let json = clip.toJSON()
        let parsed = try AnimationClip.parse(json)
        let parsedTrack = parsed.tracks[0]
        #expect(parsedTrack.getInterpolation() == .bezier)
        #expect(parsedTrack.settings?.inTangents == [-0.5, 0, 0.5, 1])
        #expect(parsedTrack.settings?.outTangents == [0.5, 0, 1.5, 1])
    }

    @Test("findByName")
    func findByName() {
        let clip1 = AnimationClip("walk", 1, [])
        let clip2 = AnimationClip("run", 1, [])
        #expect(AnimationClip.findByName([clip1, clip2], "run") === clip2)
        #expect(AnimationClip.findByName([clip1, clip2], "missing") == nil)

        let object = Object3D()
        object.animations.append(clip1)
        object.animations.append(clip2)
        #expect(AnimationClip.findByName(object, "walk") === clip1)
        #expect(AnimationClip.findByName(object, "nope") == nil)
    }

    @Test("parse unsupported track type throws")
    func parseUnsupportedTrackType() {
        let json: [String: Any] = [
            "tracks": [
                ["name": ".x", "type": "unknownType", "times": [0, 1], "values": [0, 1]]
            ]
        ]
        #expect(throws: AnimationError.self) {
            _ = try AnimationClip.parse(json)
        }
    }

    @Test("CreateFromMorphTargetSequence")
    func createFromMorphTargetSequence() {
        let smile = BufferAttribute(TypedArray([CGFloat](repeating: 0, count: 9)), 3)
        smile.name = "smile"
        let clip = AnimationClip.CreateFromMorphTargetSequence("morph", [smile], 30, false)
        #expect(clip.name == "morph")
        #expect(clip.tracks.count == 1)
        let track = clip.tracks[0] as? NumberKeyframeTrack
        #expect(track?.name == ".morphTargetInfluences[smile]")
        let expectedTimes: [CGFloat] = [0, 0, 0, 1 / 30]
        #expect(track?.times == expectedTimes)
        #expect(track?.values == [0, 1, 0, 0])
        #expect(clip.duration == CGFloat(1) / 30)
    }
}
